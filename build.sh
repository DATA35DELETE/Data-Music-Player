#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="${SCRIPT_DIR}/src"
APP_DIR="${SCRIPT_DIR}/app"
BUILD_DIR="${SRC_DIR}/build-release"

log() {
    printf '\033[1;34m[build.sh]\033[0m %s\n' "$1"
}

warn() {
    printf '\033[1;33m[UYARI]\033[0m %s\n' "$1"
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

install_optional_pkgs() {
    local mgr="$1"
    shift
    for pkg in "$@"; do
        case "$mgr" in
            apt)    $SUDO apt-get install -y "$pkg" >/dev/null 2>&1 || warn "İsteğe bağlı paket atlandı: $pkg" ;;
            dnf)    $SUDO dnf install -y "$pkg" >/dev/null 2>&1 || warn "İsteğe bağlı paket atlandı: $pkg" ;;
            pacman) $SUDO pacman -S --needed --noconfirm "$pkg" >/dev/null 2>&1 || warn "İsteğe bağlı paket atlandı: $pkg" ;;
            zypper) $SUDO zypper --non-interactive install --no-recommends "$pkg" >/dev/null 2>&1 || warn "İsteğe bağlı paket atlandı: $pkg" ;;
            apk)    $SUDO apk add --no-cache "$pkg" >/dev/null 2>&1 || warn "İsteğe bağlı paket atlandı: $pkg" ;;
            xbps)   $SUDO xbps-install -Sy "$pkg" >/dev/null 2>&1 || warn "İsteğe bağlı paket atlandı: $pkg" ;;
        esac
    done
}

install_dependencies() {
    log "Linux dağıtımı ve paket yöneticisi algılanıyor..."

    if command -v apt-get >/dev/null 2>&1; then
        log "APT (Debian / Ubuntu / Pardus / Mint / Pop!_OS / Kali) tespit edildi."
        $SUDO apt-get update

        local taglib_pkg="libtag1-dev"
        if apt-cache policy libtag-dev 2>/dev/null | grep -qE 'Candidate:\s+[^<(]'; then
            taglib_pkg="libtag-dev"
        fi

        $SUDO apt-get install -y \
            build-essential cmake ninja-build git pkg-config binutils \
            qt6-base-dev qt6-multimedia-dev qt6-svg-dev \
            "$taglib_pkg" libx11-dev \
            ffmpeg nodejs unzip \
            gstreamer1.0-plugins-base gstreamer1.0-plugins-good

        install_optional_pkgs apt \
            libxcb-cursor0 qt6-wayland \
            gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly gstreamer1.0-libav

    elif command -v dnf >/dev/null 2>&1; then
        log "DNF (Fedora / RHEL / Rocky / Alma / Nobara) tespit edildi."
        local ffmpeg_pkg="ffmpeg"
        if ! dnf info ffmpeg >/dev/null 2>&1 && dnf info ffmpeg-free >/dev/null 2>&1; then
            ffmpeg_pkg="ffmpeg-free"
        fi

        $SUDO dnf install -y \
            gcc-c++ cmake ninja-build git pkgconf-pkg-config binutils \
            qt6-qtbase-devel qt6-qtmultimedia-devel qt6-qtsvg-devel \
            taglib-devel libX11-devel \
            "$ffmpeg_pkg" nodejs unzip \
            gstreamer1-plugins-base gstreamer1-plugins-good

        install_optional_pkgs dnf \
            xcb-util-cursor qt6-qtwayland gstreamer1-libav

    elif command -v pacman >/dev/null 2>&1; then
        log "Pacman (Arch / Manjaro / EndeavourOS / CachyOS) tespit edildi."
        $SUDO pacman -Sy --needed --noconfirm \
            base-devel cmake ninja git pkgconf binutils \
            qt6-base qt6-multimedia qt6-svg \
            taglib libx11 \
            ffmpeg nodejs unzip \
            gst-plugins-base gst-plugins-good

        install_optional_pkgs pacman \
            xcb-util-cursor qt6-wayland \
            gst-plugins-bad gst-plugins-ugly gst-libav

    elif command -v zypper >/dev/null 2>&1; then
        log "Zypper (openSUSE) tespit edildi."
        $SUDO zypper --non-interactive install --no-recommends \
            gcc-c++ cmake ninja git pkg-config binutils \
            qt6-base-devel qt6-multimedia-devel qt6-svg-devel \
            libtag-devel libX11-devel \
            ffmpeg nodejs unzip \
            gstreamer-plugins-base gstreamer-plugins-good

        install_optional_pkgs zypper \
            libxcb-cursor0 qt6-wayland gstreamer-plugins-libav

    elif command -v apk >/dev/null 2>&1; then
        log "APK (Alpine Linux) tespit edildi."
        $SUDO apk add --no-cache \
            build-base cmake ninja git pkgconf binutils \
            qt6-qtbase-dev qt6-qtmultimedia-dev qt6-qtsvg-dev \
            taglib-dev libx11-dev \
            ffmpeg nodejs unzip \
            gst-plugins-base gst-plugins-good

        install_optional_pkgs apk \
            qt6-qtwayland gst-libav

    elif command -v xbps-install >/dev/null 2>&1; then
        log "XBPS (Void Linux) tespit edildi."
        $SUDO xbps-install -Sy \
            base-devel cmake ninja git pkg-config binutils \
            qt6-base-devel qt6-multimedia-devel qt6-svg-devel \
            taglib-devel libX11-devel \
            ffmpeg nodejs unzip \
            gst-plugins-base1 gst-plugins-good1

        install_optional_pkgs xbps \
            xcb-util-cursor qt6-wayland gst-libav

    else
        err "Desteklenen bir paket yöneticisi (apt, dnf, pacman, zypper, apk, xbps) bulunamadı."
    fi
}

if [ ! -d "$SRC_DIR" ]; then
    err "'src' klasörü bulunamadı: $SRC_DIR"
fi

install_dependencies

if [ ! -f "$SRC_DIR/3rdparty/QHotkey/CMakeLists.txt" ] || [ ! -f "$SRC_DIR/3rdparty/json/CMakeLists.txt" ]; then
    log "Alt modüller (QHotkey / nlohmann-json) hazırlanıyor..."
    if [ -d "$SRC_DIR/.git" ] && [ -f "$SRC_DIR/.gitmodules" ]; then
        git -C "$SRC_DIR" submodule update --init --recursive || true
    fi
    mkdir -p "$SRC_DIR/3rdparty"
    if [ ! -f "$SRC_DIR/3rdparty/QHotkey/CMakeLists.txt" ]; then
        rm -rf "$SRC_DIR/3rdparty/QHotkey"
        git clone --depth 1 https://github.com/Skycoder42/QHotkey.git "$SRC_DIR/3rdparty/QHotkey"
    fi
    if [ ! -f "$SRC_DIR/3rdparty/json/CMakeLists.txt" ]; then
        rm -rf "$SRC_DIR/3rdparty/json"
        git clone --depth 1 https://github.com/nlohmann/json.git "$SRC_DIR/3rdparty/json"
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
    -DCMAKE_BUILD_TYPE=Release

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
