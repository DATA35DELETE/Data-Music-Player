#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_NAME="data-music-player"
BIN_NAME="dataMusicPlayer"
DISPLAY_NAME="Data Music Player"
APP_VERSION="1.4"
ONLY_TARGET=""

while [ "$#" -gt 0 ]; do
    case "$1" in
        --only)
            shift
            ONLY_TARGET="${1:-}"
            [ -n "$ONLY_TARGET" ] || err "--only için tür belirtin: deb, rpm, arch, appimage"
            ;;
        --only=*)
            ONLY_TARGET="${1#--only=}"
            ;;
        *)
            APP_VERSION="$1"
            ;;
    esac
    shift
done

PACKAGES_DIR="${SCRIPT_DIR}/packages"
WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/dmp-pkg-XXXXXX")"
CACHE_DIR="${HOME}/.cache/data-music-player-pkg"

cleanup() {
    rm -rf "$WORK_DIR"
}
trap cleanup EXIT

log() {
    printf '\033[1;34m[buildPackages.sh]\033[0m %s\n' "$1"
}

warn() {
    printf '\033[1;33m[UYARI]\033[0m %s\n' "$1"
}

err() {
    printf '\033[1;31m[HATA]\033[0m %s\n' "$1" >&2
    exit 1
}

# Mimari tespiti
UNAME_ARCH="$(uname -m)"
case "$UNAME_ARCH" in
    x86_64|amd64)
        DEB_ARCH="amd64"
        RPM_ARCH="x86_64"
        ARCH_ARCH="x86_64"
        APPIMAGE_ARCH="x86_64"
        ;;
    aarch64|arm64)
        DEB_ARCH="arm64"
        RPM_ARCH="aarch64"
        ARCH_ARCH="aarch64"
        APPIMAGE_ARCH="aarch64"
        ;;
    *)
        err "Desteklenmeyen mimari: $UNAME_ARCH"
        ;;
esac

# Kaynak dizini belirle (kök dizin veya src/)
if [ -f "${SCRIPT_DIR}/CMakeLists.txt" ]; then
    SRC_DIR="${SCRIPT_DIR}"
elif [ -f "${SCRIPT_DIR}/src/CMakeLists.txt" ]; then
    SRC_DIR="${SCRIPT_DIR}/src"
else
    err "CMakeLists.txt bulunamadı (${SCRIPT_DIR} veya ${SCRIPT_DIR}/src)."
fi

# Gerekli derleme ve paketleme araçlarını kur (eksikse)
ensure_build_and_pkg_tools() {
    local need_install=0
    local required_cmds=(cmake ninja g++ git pkg-config zstd curl)
    if command -v apt-get >/dev/null 2>&1; then
        [ "$ONLY_TARGET" = "" ] || [ "$ONLY_TARGET" = "deb" ] && required_cmds+=(dpkg-deb)
        [ "$ONLY_TARGET" = "" ] || [ "$ONLY_TARGET" = "rpm" ] && required_cmds+=(rpmbuild)
    elif command -v dnf >/dev/null 2>&1; then
        [ "$ONLY_TARGET" = "" ] || [ "$ONLY_TARGET" = "rpm" ] && required_cmds+=(rpmbuild)
    fi

    for cmd in "${required_cmds[@]}"; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            need_install=1
            break
        fi
    done

    if [ "$need_install" -eq 0 ] && pkg-config --exists taglib 2>/dev/null; then
        return 0
    fi

    local sudo_cmd=""
    if [ "$(id -u)" -ne 0 ]; then
        if command -v sudo >/dev/null 2>&1; then
            sudo_cmd="sudo"
        else
            err "Eksik paketleri kurmak için root yetkisi veya 'sudo' gerekli."
        fi
    fi

    if command -v apt-get >/dev/null 2>&1; then
        log "Debian/Ubuntu derleme ve paketleme bağımlılıkları kuruluyor..."
        $sudo_cmd apt-get update
        local taglib_pkg="libtag1-dev"
        if apt-cache policy libtag-dev 2>/dev/null | grep -qE 'Candidate:\s+[^<(]'; then
            taglib_pkg="libtag-dev"
        fi
        $sudo_cmd apt-get install -y \
            build-essential cmake ninja-build git pkg-config binutils \
            qt6-base-dev qt6-multimedia-dev qt6-svg-dev \
            "$taglib_pkg" zlib1g-dev libutfcpp-dev libx11-dev \
            dpkg-dev rpm zstd curl file
    elif command -v dnf >/dev/null 2>&1; then
        log "DNF derleme ve paketleme bağımlılıkları kuruluyor..."
        $sudo_cmd dnf install -y \
            gcc-c++ cmake ninja-build git pkgconf-pkg-config binutils \
            qt6-qtbase-devel qt6-qtmultimedia-devel qt6-qtsvg-devel \
            taglib-devel zlib-devel utf8cpp-devel libX11-devel \
            rpm-build zstd curl file
    elif command -v pacman >/dev/null 2>&1; then
        log "Pacman derleme ve paketleme bağımlılıkları kuruluyor..."
        $sudo_cmd pacman -Syu --needed --noconfirm \
            base-devel cmake ninja git pkgconf binutils \
            qt6-base qt6-multimedia qt6-svg \
            taglib libx11 \
            zstd curl file
    fi
}

ensure_build_and_pkg_tools

# Gerekli araç kontrolleri
for cmd in cmake tar zstd; do
    command -v "$cmd" >/dev/null 2>&1 || err "'$cmd' komutu bulunamadı. Lütfen kurun."
done

# Alt modül kontrolleri (QHotkey & nlohmann/json)
if [ ! -f "${SRC_DIR}/3rdparty/QHotkey/CMakeLists.txt" ] || [ ! -f "${SRC_DIR}/3rdparty/json/CMakeLists.txt" ]; then
    log "Alt modüller (QHotkey / nlohmann-json) hazırlanıyor..."
    if [ -d "${SRC_DIR}/.git" ] && [ -f "${SRC_DIR}/.gitmodules" ]; then
        git -C "${SRC_DIR}" submodule update --init --recursive || true
    fi
    mkdir -p "${SRC_DIR}/3rdparty"
    if [ ! -f "${SRC_DIR}/3rdparty/QHotkey/CMakeLists.txt" ]; then
        rm -rf "${SRC_DIR}/3rdparty/QHotkey"
        git clone --depth 1 https://github.com/Skycoder42/QHotkey.git "${SRC_DIR}/3rdparty/QHotkey"
    fi
    if [ ! -f "${SRC_DIR}/3rdparty/json/CMakeLists.txt" ]; then
        rm -rf "${SRC_DIR}/3rdparty/json"
        git clone --depth 1 https://github.com/nlohmann/json.git "${SRC_DIR}/3rdparty/json"
    fi
fi

# Uygulamayı Release modunda derle
BUILD_DIR="${WORK_DIR}/build"
CMAKE_GEN=()
if command -v ninja >/dev/null 2>&1; then
    CMAKE_GEN=(-G Ninja)
fi
JOBS="$(nproc 2>/dev/null || echo 4)"

# Sistemdeki TagLib < 2.0 ise TagLib 2.0.2'yi statik olarak derle
EXTRA_CMAKE_ARGS=()
TAGLIB_VER="$(pkg-config --modversion taglib 2>/dev/null || echo "0")"
TAGLIB_MAJOR="${TAGLIB_VER%%.*}"
if [ "${TAGLIB_MAJOR:-0}" -lt 2 ] 2>/dev/null; then
    TAGLIB_PREFIX="${WORK_DIR}/taglib2"
    TAGLIB_TAR="${WORK_DIR}/taglib-2.0.2.tar.gz"
    TAGLIB_SRC="${WORK_DIR}/taglib-2.0.2"
    log "Sistem TagLib sürümü (${TAGLIB_VER}) < 2.0; TagLib 2.0.2 statik olarak derleniyor..."
    curl -fL --retry 3 -o "${TAGLIB_TAR}" "https://github.com/taglib/taglib/releases/download/v2.0.2/taglib-2.0.2.tar.gz"
    tar -xzf "${TAGLIB_TAR}" -C "${WORK_DIR}"
    cmake -S "${TAGLIB_SRC}" -B "${WORK_DIR}/taglib-build" "${CMAKE_GEN[@]}" \
        -DCMAKE_BUILD_TYPE=Release \
        -DBUILD_SHARED_LIBS=OFF \
        -DBUILD_TESTING=OFF \
        -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
        -DCMAKE_INSTALL_PREFIX="${TAGLIB_PREFIX}"
    cmake --build "${WORK_DIR}/taglib-build" --parallel "${JOBS}"
    cmake --install "${WORK_DIR}/taglib-build"
    cat > "${WORK_DIR}/find_zlib.cmake" << 'EOF'
find_package(ZLIB QUIET)
EOF
    EXTRA_CMAKE_ARGS+=("-DCMAKE_PREFIX_PATH=${TAGLIB_PREFIX}" "-DCMAKE_PROJECT_INCLUDE=${WORK_DIR}/find_zlib.cmake")
fi

log "Uygulama Release modunda derleniyor (v${APP_VERSION})..."
cmake -S "${SRC_DIR}" -B "${BUILD_DIR}" "${CMAKE_GEN[@]}" \
    "${EXTRA_CMAKE_ARGS[@]}" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_RPATH='$ORIGIN/lib' \
    -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON
cmake --build "${BUILD_DIR}" --config Release --parallel "${JOBS}"

BUILT_BIN="${BUILD_DIR}/${BIN_NAME}"
if [ ! -f "${BUILT_BIN}" ]; then
    BUILT_BIN="$(find "${BUILD_DIR}" -maxdepth 3 -type f -name "${BIN_NAME}" -executable | head -n 1 || true)"
fi
[ -f "${BUILT_BIN}" ] || err "Derlenen '${BIN_NAME}' ikili dosyası bulunamadı."

if command -v strip >/dev/null 2>&1; then
    strip --strip-unneeded "${BUILT_BIN}" || true
fi

# İkon dosyalarını kontrol et (SVG + PNG öncelikli)
ICON_SVG="${SRC_DIR}/icon.svg"
[ -f "${ICON_SVG}" ] || ICON_SVG="${SRC_DIR}/assets/icons/nota.svg"
ICON_PNG="${SRC_DIR}/icon.png"
[ -f "${ICON_SVG}" ] || err "SVG ikon dosyası bulunamadı."
[ -f "${ICON_PNG}" ] || err "PNG ikon dosyası bulunamadı."

mkdir -p "${PACKAGES_DIR}"

# Ortak dosya ağacı oluşturucu (usr/ altında sistem kurulumu)
populate_usr_tree() {
    local root="$1"

    mkdir -p \
        "${root}/usr/bin" \
        "${root}/usr/lib/${BIN_NAME}" \
        "${root}/usr/lib/${BIN_NAME}/lib" \
        "${root}/usr/share/applications" \
        "${root}/usr/share/icons/hicolor/scalable/apps" \
        "${root}/usr/share/icons/hicolor/256x256/apps" \
        "${root}/usr/share/pixmaps"

    # Gerçek ikili dosya, varsayılan config ve TagLib kütüphanesi
    install -m 755 "${BUILT_BIN}" "${root}/usr/lib/${BIN_NAME}/${BIN_NAME}"
    if [ -f "${SRC_DIR}/config.ini" ]; then
        install -m 644 "${SRC_DIR}/config.ini" "${root}/usr/lib/${BIN_NAME}/config.ini"
    fi

    local taglib_so
    taglib_so="$(ldd "${BUILT_BIN}" 2>/dev/null | awk '/libtag\.so\./ {print $3; exit}' || true)"
    if [ -n "${taglib_so}" ] && [ -f "${taglib_so}" ]; then
        cp -L "${taglib_so}" "${root}/usr/lib/${BIN_NAME}/lib/$(basename "${taglib_so}")"
        chmod 755 "${root}/usr/lib/${BIN_NAME}/lib/$(basename "${taglib_so}")"
    else
        log "TagLib statik olarak bağlandı (harici libtag.so gerekmiyor)."
    fi

    # Kullanıcı başına yazılabilir çalışma dizini sarmalayıcısı
    cat > "${root}/usr/bin/${BIN_NAME}" << 'EOF'
#!/usr/bin/env bash
set -e
USER_DATA_BASE="${XDG_DATA_HOME:-$HOME/.local/share}/dataMusicPlayer"
APP_RUN_DIR="${USER_DATA_BASE}/app"
mkdir -p "${APP_RUN_DIR}"
if [ ! -f "${APP_RUN_DIR}/config.ini" ] && [ -f "/usr/lib/dataMusicPlayer/config.ini" ]; then
    cp "/usr/lib/dataMusicPlayer/config.ini" "${APP_RUN_DIR}/config.ini"
fi
export LD_LIBRARY_PATH="/usr/lib/dataMusicPlayer/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
cd "${APP_RUN_DIR}"
exec "/usr/lib/dataMusicPlayer/dataMusicPlayer" "$@"
EOF
    chmod 755 "${root}/usr/bin/${BIN_NAME}"

    # İkonlar (SVG + 256x256 PNG + pixmaps)
    install -m 644 "${ICON_SVG}" "${root}/usr/share/icons/hicolor/scalable/apps/${BIN_NAME}.svg"
    install -m 644 "${ICON_PNG}" "${root}/usr/share/icons/hicolor/256x256/apps/${BIN_NAME}.png"
    install -m 644 "${ICON_PNG}" "${root}/usr/share/pixmaps/${BIN_NAME}.png"

    # .desktop dosyası
    cat > "${root}/usr/share/applications/${BIN_NAME}.desktop" << EOF
[Desktop Entry]
Type=Application
Name=${DISPLAY_NAME}
GenericName=Music Player
Comment=Modern, hafif ve özelleştirilebilir masaüstü müzik çalar
Exec=${BIN_NAME} %U
Icon=${BIN_NAME}
Terminal=false
Categories=AudioVideo;Audio;Player;Qt;
StartupWMClass=${BIN_NAME}
EOF
    chmod 644 "${root}/usr/share/applications/${BIN_NAME}.desktop"
}

# ==============================================================================
# 1. .deb Paketi (Debian / Ubuntu / Pardus / Mint / Kali)
# ==============================================================================
build_deb() {
    if ! command -v dpkg-deb >/dev/null 2>&1; then
        warn "'dpkg-deb' bulunamadı, .deb paketi atlanıyor."
        return 0
    fi

    log ".deb paketi oluşturuluyor..."
    local deb_root="${WORK_DIR}/deb_pkg"
    populate_usr_tree "${deb_root}"
    mkdir -p "${deb_root}/DEBIAN"

    local installed_kb
    installed_kb="$(du -sk "${deb_root}/usr" | awk '{print $1}')"

    cat > "${deb_root}/DEBIAN/control" << EOF
Package: ${APP_NAME}
Version: ${APP_VERSION}
Section: sound
Priority: optional
Architecture: ${DEB_ARCH}
Installed-Size: ${installed_kb}
Maintainer: Muhammet Enes Karaboga <data.delete3509@gmail.com>
Homepage: https://github.com/DATA35DELETE/Data-Music-Player
Depends: libc6, libstdc++6, zlib1g, libqt6core6t64 | libqt6core6, libqt6gui6t64 | libqt6gui6, libqt6widgets6t64 | libqt6widgets6, libqt6network6t64 | libqt6network6, libqt6multimedia6, libqt6svg6, libqt6dbus6t64 | libqt6dbus6, libx11-6, libxcb-cursor0, ffmpeg, nodejs, unzip, gstreamer1.0-plugins-base, gstreamer1.0-plugins-good
Recommends: qt6-wayland, gstreamer1.0-plugins-bad, gstreamer1.0-plugins-ugly, gstreamer1.0-libav
Description: Modern, hafif ve ozellestirilebilir masaustu muzik calar
 Data Music Player, C++17 ve Qt 6 ile gelistirilmis; coklu format destegi
 (MP3, Opus, M4A, FLAC, WAV, WebM), TagLib kapak ayristirma, dinamik SVG
 temalar, yuzen mini oynatici ve medya indirici iceren muzik calardir.
EOF

    cat > "${deb_root}/DEBIAN/postinst" << 'EOF'
#!/bin/sh
set -e
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
fi
EOF
    chmod 755 "${deb_root}/DEBIAN/postinst"

    cat > "${deb_root}/DEBIAN/postrm" << 'EOF'
#!/bin/sh
set -e
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
fi
EOF
    chmod 755 "${deb_root}/DEBIAN/postrm"

    local out_deb="${PACKAGES_DIR}/${BIN_NAME}-${APP_VERSION}.deb"
    dpkg-deb --build --root-owner-group "${deb_root}" "${out_deb}" >/dev/null
    log "Hazır: ${out_deb}"
}

# ==============================================================================
# 2. .rpm Paketi (Fedora / RHEL / openSUSE / Alma / Rocky)
# ==============================================================================
build_rpm() {
    if ! command -v rpmbuild >/dev/null 2>&1; then
        warn "'rpmbuild' bulunamadı, .rpm paketi atlanıyor."
        return 0
    fi

    log ".rpm paketi oluşturuluyor..."
    local rpm_top="${WORK_DIR}/rpmbuild"
    local rpm_stage="${WORK_DIR}/rpm_stage"
    mkdir -p "${rpm_top}"/{BUILD,RPMS,SOURCES,SPECS,SRPMS,TMP}
    populate_usr_tree "${rpm_stage}"

    cat > "${rpm_top}/SPECS/${APP_NAME}.spec" << EOF
%global debug_package %{nil}

Name:           ${APP_NAME}
Version:        ${APP_VERSION}
Release:        1
Summary:        Modern, hafif ve ozellestirilebilir masaustu muzik calar
License:        LGPL-2.1-only
URL:            https://github.com/DATA35DELETE/Data-Music-Player
AutoReqProv:    no
Requires:       qt6-qtbase, qt6-qtmultimedia, qt6-qtsvg, zlib, libX11, (ffmpeg or ffmpeg-free), nodejs, unzip, gstreamer1-plugins-base, gstreamer1-plugins-good
Recommends:     qt6-qtwayland, xcb-util-cursor, gstreamer1-libav

%description
Data Music Player, C++17 ve Qt 6 altyapisiyla gelistirilmis modern, hafif
ve yuksek duzeyde ozellestirilebilir masaustu muzik calar ve medya aracidir.

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}
cp -a "${rpm_stage}/usr" %{buildroot}/

%post
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
fi

%postun
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
fi

%files
/usr/bin/${BIN_NAME}
/usr/lib/${BIN_NAME}
/usr/share/applications/${BIN_NAME}.desktop
/usr/share/icons/hicolor/scalable/apps/${BIN_NAME}.svg
/usr/share/icons/hicolor/256x256/apps/${BIN_NAME}.png
/usr/share/pixmaps/${BIN_NAME}.png
EOF

    if ! rpmbuild --define "_topdir ${rpm_top}" --define "_tmppath ${rpm_top}/TMP" --target "${RPM_ARCH}" -bb "${rpm_top}/SPECS/${APP_NAME}.spec" >"${rpm_top}/rpmbuild.log" 2>&1; then
        cat "${rpm_top}/rpmbuild.log" >&2
        err "rpmbuild başarısız oldu."
    fi
    local built_rpm
    built_rpm="$(find "${rpm_top}/RPMS" -type f -name "*.rpm" | head -n 1 || true)"
    [ -f "${built_rpm}" ] || err ".rpm dosyası üretilemedi."

    local out_rpm="${PACKAGES_DIR}/${BIN_NAME}-${APP_VERSION}.rpm"
    mv "${built_rpm}" "${out_rpm}"
    log "Hazır: ${out_rpm}"
}

# ==============================================================================
# 3. .pkg.tar.zst Paketi (Arch Linux / Manjaro / EndeavourOS)
# ==============================================================================
build_arch_pkg() {
    log ".pkg.tar.zst (Arch/Pacman) paketi oluşturuluyor..."
    local arch_root="${WORK_DIR}/arch_pkg"
    populate_usr_tree "${arch_root}"

    local installed_bytes
    installed_bytes="$(du -sb "${arch_root}/usr" | awk '{print $1}')"
    local build_date
    build_date="$(date +%s)"

    cat > "${arch_root}/.PKGINFO" << EOF
pkgname = ${APP_NAME}
pkgbase = ${APP_NAME}
pkgver = ${APP_VERSION}-1
pkgdesc = Modern, hafif ve ozellestirilebilir masaustu muzik calar
url = https://github.com/DATA35DELETE/Data-Music-Player
builddate = ${build_date}
packager = Muhammet Enes Karaboga <data.delete3509@gmail.com>
size = ${installed_bytes}
arch = ${ARCH_ARCH}
license = LGPL-2.1-only
depend = qt6-base
depend = qt6-multimedia
depend = qt6-svg
depend = zlib
depend = libx11
depend = xcb-util-cursor
depend = ffmpeg
depend = nodejs
depend = unzip
depend = gst-plugins-base
depend = gst-plugins-good
optdepend = qt6-wayland: Wayland masaustu ortami destegi
optdepend = gst-plugins-bad: Ek ses kodek destegi
optdepend = gst-plugins-ugly: Ek ses kodek destegi
optdepend = gst-libav: FFmpeg tabanli ek kodek destegi
EOF

    local out_arch="${PACKAGES_DIR}/${BIN_NAME}-${APP_VERSION}.pkg.tar.zst"
    tar --numeric-owner --owner=0 --group=0 -C "${arch_root}" -cf - .PKGINFO usr | zstd -q -T0 -19 -o "${out_arch}"
    log "Hazır: ${out_arch}"
}

# ==============================================================================
# 4. AppImage Paketi (Evrensel Linux)
# ==============================================================================
build_appimage() {
    log "AppImage paketi oluşturuluyor..."
    local appdir="${WORK_DIR}/AppDir"
    populate_usr_tree "${appdir}"

    # AppImage kök simgeleri ve .desktop
    cp "${ICON_PNG}" "${appdir}/${BIN_NAME}.png"
    cp "${ICON_PNG}" "${appdir}/.DirIcon"
    cp "${appdir}/usr/share/applications/${BIN_NAME}.desktop" "${appdir}/${BIN_NAME}.desktop"

    cat > "${appdir}/AppRun" << 'EOF'
#!/usr/bin/env bash
set -e
HERE="$(dirname "$(readlink -f "$0")")"
USER_DATA_BASE="${XDG_DATA_HOME:-$HOME/.local/share}/dataMusicPlayer"
APP_RUN_DIR="${USER_DATA_BASE}/app"
mkdir -p "${APP_RUN_DIR}"
if [ ! -f "${APP_RUN_DIR}/config.ini" ] && [ -f "${HERE}/usr/lib/dataMusicPlayer/config.ini" ]; then
    cp "${HERE}/usr/lib/dataMusicPlayer/config.ini" "${APP_RUN_DIR}/config.ini"
fi
export LD_LIBRARY_PATH="${HERE}/usr/lib/dataMusicPlayer/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
cd "${APP_RUN_DIR}"
exec "${HERE}/usr/lib/dataMusicPlayer/dataMusicPlayer" "$@"
EOF
    chmod 755 "${appdir}/AppRun"

    local appimagetool_bin=""
    if command -v appimagetool >/dev/null 2>&1; then
        appimagetool_bin="$(command -v appimagetool)"
    else
        mkdir -p "${CACHE_DIR}"
        local cached_tool="${CACHE_DIR}/appimagetool-${APPIMAGE_ARCH}.AppImage"
        if [ ! -x "${cached_tool}" ]; then
            local url="https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-${APPIMAGE_ARCH}.AppImage"
            log "appimagetool indiriliyor..."
            if command -v curl >/dev/null 2>&1; then
                curl -fL --retry 3 -o "${cached_tool}" "${url}"
            elif command -v wget >/dev/null 2>&1; then
                wget -q -O "${cached_tool}" "${url}"
            else
                err "appimagetool indirmek için 'curl' veya 'wget' gerekli."
            fi
            chmod 755 "${cached_tool}"
        fi
        appimagetool_bin="${cached_tool}"
    fi

    local out_appimage="${PACKAGES_DIR}/${BIN_NAME}-${APP_VERSION}.AppImage"
    if ! ARCH="${APPIMAGE_ARCH}" "${appimagetool_bin}" --appimage-extract-and-run "${appdir}" "${out_appimage}" >"${WORK_DIR}/appimage.log" 2>&1; then
        cat "${WORK_DIR}/appimage.log" >&2
        err "appimagetool başarısız oldu."
    fi
    chmod 755 "${out_appimage}"
    log "Hazır: ${out_appimage}"
}

case "$ONLY_TARGET" in
    "")
        build_deb
        build_rpm
        build_arch_pkg
        build_appimage
        ;;
    deb)      build_deb ;;
    rpm)      build_rpm ;;
    arch)     build_arch_pkg ;;
    appimage) build_appimage ;;
    *)        err "Geçersiz --only değeri: $ONLY_TARGET (deb, rpm, arch, appimage)" ;;
esac

log "Tüm paketleme işlemleri tamamlandı! Çıktılar:"
ls -lh "${PACKAGES_DIR}"
