#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="${SCRIPT_DIR}/src"
APP_DIR="${SCRIPT_DIR}/app"
BUILD_DIR="${SRC_DIR}/build-release"

log() {
    printf '\033[1;34m[build.sh]\033[0m %s\n' "$1"
}

err() {
    printf '\033[1;31m[HATA]\033[0m %s\n' "$1" >&2
    exit 1
}

if [ "$(id -u)" -eq 0 ]; then
    SUDO=""
elif command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
else
    err "Paket kurulumu için root yetkisi veya 'sudo' gerekli."
fi

install_dependencies() {
    log "Linux dağıtımı ve paket yöneticisi algılanıyor..."

    if command -v apt-get >/dev/null 2>&1; then
        log "APT (Pardus / Debian / Ubuntu / Mint / Pop!_OS) tespit edildi."
        $SUDO apt-get update
        local taglib_pkg="libtag1-dev"
        if apt-cache show libtag-dev >/dev/null 2>&1; then
            taglib_pkg="libtag-dev"
        fi
        $SUDO apt-get install -y \
            build-essential cmake ninja-build git pkg-config binutils \
            qt6-base-dev qt6-multimedia-dev qt6-svg-dev qt6-dbus-dev \
            gstreamer1.0-plugins-base gstreamer1.0-plugins-good \
            gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly gstreamer1.0-libav \
            "$taglib_pkg" libx11-dev \
            ffmpeg nodejs unzip

    elif command -v dnf >/dev/null 2>&1; then
        log "DNF (Fedora / RHEL / Rocky / Alma) tespit edildi."
        local ffmpeg_pkg="ffmpeg"
        if ! dnf info ffmpeg >/dev/null 2>&1 && dnf info ffmpeg-free >/dev/null 2>&1; then
            ffmpeg_pkg="ffmpeg-free"
        fi
        $SUDO dnf install -y \
            gcc-c++ cmake ninja-build git pkgconf-pkg-config binutils \
            qt6-qtbase-devel qt6-qtmultimedia-devel qt6-qtsvg-devel qt6-qtdbus-devel \
            gstreamer1-plugins-base gstreamer1-plugins-good gstreamer1-libav \
            taglib-devel libX11-devel \
            "$ffmpeg_pkg" nodejs unzip

    elif command -v pacman >/dev/null 2>&1; then
        log "Pacman (Arch / Manjaro / EndeavourOS) tespit edildi."
        $SUDO pacman -Sy --needed --noconfirm \
            base-devel cmake ninja git pkgconf binutils \
            qt6-base qt6-multimedia qt6-svg \
            gst-plugins-base gst-plugins-good gst-plugins-bad gst-plugins-ugly gst-libav \
            taglib libx11 \
            ffmpeg nodejs unzip

    elif command -v zypper >/dev/null 2>&1; then
        log "Zypper (openSUSE) tespit edildi."
        $SUDO zypper --non-interactive install --no-recommends \
            gcc-c++ cmake ninja git pkg-config binutils \
            qt6-base-devel qt6-multimedia-devel qt6-svg-devel qt6-dbus-devel \
            gstreamer-plugins-base gstreamer-plugins-good gstreamer-plugins-libav \
            libtag-devel libX11-devel \
            ffmpeg nodejs unzip

    elif command -v apk >/dev/null 2>&1; then
        log "APK (Alpine Linux) tespit edildi."
        $SUDO apk add --no-cache \
            build-base cmake ninja git pkgconf binutils \
            qt6-qtbase-dev qt6-qtmultimedia-dev qt6-qtsvg-dev \
            gst-plugins-base gst-plugins-good gst-libav \
            taglib-dev libx11-dev \
            ffmpeg nodejs unzip

    elif command -v xbps-install >/dev/null 2>&1; then
        log "XBPS (Void Linux) tespit edildi."
        $SUDO xbps-install -Sy \
            base-devel cmake ninja git pkg-config binutils \
            qt6-base-devel qt6-multimedia-devel qt6-svg-devel \
            gst-plugins-base1 gst-plugins-good1 gst-libav \
            taglib-devel libX11-devel \
            ffmpeg nodejs unzip

    else
        err "Desteklenen bir paket yöneticisi (apt, dnf, pacman, zypper, apk, xbps) bulunamadı."
    fi
}

if [ ! -d "$SRC_DIR" ]; then
    err "'src' klasörü bulunamadı: $SRC_DIR"
fi

install_dependencies

if [ ! -f "$SRC_DIR/3rdparty/QHotkey/CMakeLists.txt" ]; then
    log "QHotkey bağımlılığı hazırlanıyor..."
    if [ -d "$SRC_DIR/.git" ] && [ -f "$SRC_DIR/.gitmodules" ]; then
        git -C "$SRC_DIR" submodule update --init --recursive || true
    fi
    if [ ! -f "$SRC_DIR/3rdparty/QHotkey/CMakeLists.txt" ]; then
        rm -rf "$SRC_DIR/3rdparty/QHotkey"
        mkdir -p "$SRC_DIR/3rdparty"
        git clone --depth 1 https://github.com/Skycoder42/QHotkey.git "$SRC_DIR/3rdparty/QHotkey"
    fi
fi

rm -rf "$BUILD_DIR"

log "CMake Release modunda yapılandırılıyor..."
CMAKE_GENERATOR_ARGS=()
if command -v ninja >/dev/null 2>&1; then
    CMAKE_GENERATOR_ARGS=(-G Ninja)
fi

cmake -S "$SRC_DIR" -B "$BUILD_DIR" \
    "${CMAKE_GENERATOR_ARGS[@]}" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=ON \
    -DCMAKE_CXX_FLAGS_RELEASE="-O3 -DNDEBUG" \
    -DCMAKE_C_FLAGS_RELEASE="-O3 -DNDEBUG"

JOBS="$(nproc 2>/dev/null || echo 4)"
log "Release derlemesi başlatılıyor (${JOBS} çekirdek)..."
cmake --build "$BUILD_DIR" --config Release --parallel "$JOBS"

BIN_PATH=""
if [ -f "$BUILD_DIR/dataMusicPlayer" ]; then
    BIN_PATH="$BUILD_DIR/dataMusicPlayer"
else
    BIN_PATH="$(find "$BUILD_DIR" -maxdepth 3 -type f -name "dataMusicPlayer" -executable | head -n 1 || true)"
fi

if [ -z "$BIN_PATH" ] || [ ! -f "$BIN_PATH" ]; then
    err "Derlenen 'dataMusicPlayer' ikili dosyası bulunamadı."
fi

if command -v strip >/dev/null 2>&1; then
    log "Release ikili dosyasından debug sembolleri temizleniyor (strip)..."
    strip --strip-unneeded "$BIN_PATH" || true
fi

log "Uygulama 'app' klasörüne taşınıyor..."
mkdir -p "$APP_DIR"
mv "$BIN_PATH" "$APP_DIR/dataMusicPlayer"
chmod 755 "$APP_DIR/dataMusicPlayer"

if [ -f "$SRC_DIR/config.ini" ] && [ ! -f "$APP_DIR/config.ini" ]; then
    cp "$SRC_DIR/config.ini" "$APP_DIR/config.ini"
fi

log "Geçici derleme ve kaynak dosyaları temizleniyor..."
rm -rf "$SRC_DIR"

log "Release derlemesi tamamlandı! Uygulama hazır: $APP_DIR/dataMusicPlayer"
