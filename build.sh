#!/usr/bin/env bash
set -e

VERSION=""
VERSIONED=false
PLATFORM=""
ANDROID_ARGS="--release --obfuscate --split-debug-info=build/debug-info --tree-shake-icons -v"

usage() {
  echo "Usage: $0 <platform> [-v <version>] [--deb] [--appimage]"
  echo ""
  echo "Platforms: android, ios, linux, web, windows, macos, all"
  echo ""
  echo "Options:"
  echo "  -v, --version <version>  Build with versioned output (e.g. 1.0.2+3)"
  echo "  --deb                    Package Linux build as .deb (only for linux)"
  echo "  --appimage               Package Linux build as AppImage (only for linux)"
  echo "  -h, --help               Show this help message"
  echo ""
  echo "Examples:"
  echo "  $0 linux"
  echo "  $0 linux --deb"
  echo "  $0 linux --appimage -v 1.0.2+3"
  echo "  $0 android -v 1.0.2+3"
  echo "  $0 all"
  exit 0
}

if [ $# -eq 0 ]; then
  usage
fi

PLATFORM="${1:-all}"
shift

FORMAT=""
while [ $# -gt 0 ]; do
  case "$1" in
    -v|--version)
      VERSIONED=true
      VERSION="$2"
      shift 2
      ;;
    --deb)
      FORMAT="deb"
      shift
      ;;
    --appimage)
      FORMAT="appimage"
      shift
      ;;
    -h|--help)
      usage
      ;;
    *)
      echo "Unknown option: $1"
      usage
      ;;
  esac
done

if [ -n "$VERSION" ]; then
  echo "--- Setting version to $VERSION ---"
  flutter --version > /dev/null 2>&1 || { echo "Flutter not found"; exit 1; }
  BUILD_NAME="${VERSION%%+*}"
  BUILD_NUMBER="${VERSION#*+}"
  VERSION_ARGS="--build-name=$BUILD_NAME --build-number=$BUILD_NUMBER"
fi

OUTPUT_DIR="build"
if $VERSIONED && [ -n "$VERSION" ]; then
  OUTPUT_DIR="build/$VERSION"
  mkdir -p "$OUTPUT_DIR"
fi

build_android() {
  echo ""
  echo "=========================================="
  echo "  Building APK (all architectures)"
  echo "=========================================="
  flutter build apk $ANDROID_ARGS $VERSION_ARGS
  if $VERSIONED && [ -n "$VERSION" ]; then
    mkdir -p "$OUTPUT_DIR"
    cp build/app/outputs/flutter-apk/app-release.apk "$OUTPUT_DIR/openbible-$VERSION.apk" 2>/dev/null || true
  fi
}

build_ios() {
  echo ""
  echo "=========================================="
  echo "  Building iOS"
  echo "=========================================="
  flutter build ios --no-codesign -v $VERSION_ARGS
  echo ""
  echo "  Building iOS Archive"
  flutter build ipa --no-codesign -v $VERSION_ARGS 2>/dev/null || echo "  IPA build skipped (requires codesign setup)"
  if $VERSIONED && [ -n "$VERSION" ]; then
    cp build/ios/iphoneos/Runner.app "$OUTPUT_DIR/openbible-$VERSION.app" 2>/dev/null || true
  fi
}

_install_dpkg() {
  if command -v dpkg-deb &>/dev/null; then
    return 0
  fi
  echo "  dpkg-deb not found. Installing..."
  if command -v pacman &>/dev/null; then
    sudo pacman -S --noconfirm dpkg 2>/dev/null || {
      echo "  Run: sudo pacman -S dpkg"
      return 1
    }
  elif command -v apt &>/dev/null; then
    sudo apt install -y dpkg 2>/dev/null || {
      echo "  Run: sudo apt install dpkg"
      return 1
    }
  elif command -v dnf &>/dev/null; then
    sudo dnf install -y dpkg 2>/dev/null || {
      echo "  Run: sudo dnf install dpkg"
      return 1
    }
  else
    echo "  Install dpkg manually for your distro"
    return 1
  fi
  command -v dpkg-deb &>/dev/null
}

_install_appimagetool() {
  local tool="$HOME/.local/bin/appimagetool"
  mkdir -p "$HOME/.local/bin"
  if command -v appimagetool &>/dev/null; then
    echo "appimagetool"
    return
  fi
  if [ ! -f "$tool" ]; then
    echo "  Downloading appimagetool..."
    wget -q "https://github.com/AppImage/AppImageKit/releases/download/continuous/appimagetool-x86_64.AppImage" -O "$tool" || {
      echo "  Failed to download appimagetool"
      return 1
    }
    chmod +x "$tool"
  fi
  echo "$tool"
}

build_linux() {
  echo ""
  echo "=========================================="
  echo "  Building Linux"
  echo "=========================================="
  flutter build linux --release -v $VERSION_ARGS
  local bundle="build/linux/x64/release/bundle"

  if [ "${FORMAT:-}" = "deb" ]; then
    command -v dpkg-deb &>/dev/null || _install_dpkg
    local ver="${VERSION:-1.0.0}"
    local deb_root="build/linux-deb/openbible_$ver"
    mkdir -p "$deb_root/usr/bin"
    mkdir -p "$deb_root/usr/share/applications"
    mkdir -p "$deb_root/usr/share/icons/hicolor/256x256/apps"
    mkdir -p "$deb_root/usr/lib/openbible"
    mkdir -p "$deb_root/DEBIAN"

    cp -r "$bundle"/* "$deb_root/usr/lib/openbible/"
    cat > "$deb_root/DEBIAN/control" <<EOF
Package: openbible
Version: $ver
Section: education
Priority: optional
Architecture: amd64
Maintainer: josepht273
Description: OpenBible - A Flutter Bible application
EOF
    cat > "$deb_root/usr/share/applications/openbible.desktop" <<EOF
[Desktop Entry]
Name=OpenBible
Comment=A Flutter Bible application
Exec=/usr/lib/openbible/openbible
Icon=openbible
Terminal=false
Type=Application
Categories=Education;
EOF
    ln -sf "/usr/lib/openbible/openbible" "$deb_root/usr/bin/openbible"
    dpkg-deb --build "$deb_root" "build/openbible_$ver.deb"
    if $VERSIONED && [ -n "$VERSION" ]; then
      mkdir -p "$OUTPUT_DIR"
      cp "build/openbible_$ver.deb" "$OUTPUT_DIR/"
    fi
    echo "  .deb package: build/openbible_$ver.deb"

  elif [ "${FORMAT:-}" = "appimage" ]; then
    local tool; tool=$(_install_appimagetool)
    local ver="${VERSION:-1.0.0}"
    local appdir="build/OpenBible.AppDir"
    rm -rf "$appdir"
    mkdir -p "$appdir/usr/bin"
    cp -r "$bundle"/* "$appdir/usr/bin/"
    cat > "$appdir/AppRun" <<'EOF'
#!/bin/bash
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/usr/bin/openbible"
EOF
    chmod +x "$appdir/AppRun"
    cat > "$appdir/openbible.desktop" <<EOF
[Desktop Entry]
Name=OpenBible
Comment=A Flutter Bible application
Exec=openbible
Icon=openbible
Terminal=false
Type=Application
Categories=Education;
EOF
    local icon_src
    icon_src=$(find "$appdir" -name "*.png" -path "*/assets/*" 2>/dev/null | head -1)
    if [ -n "$icon_src" ]; then
      cp "$icon_src" "$appdir/openbible.png"
    else
      touch "$appdir/openbible.png"
    fi
    if [[ "$tool" == *.AppImage ]]; then
      APPIMAGETOOL_EXTRACT_AND_RUN=1 "$tool" "$appdir" "build/OpenBible-$ver-x86_64.AppImage" 2>&1 || \
      "$tool" --appimage-extract-and-run "$appdir" "build/OpenBible-$ver-x86_64.AppImage" 2>&1 || \
      echo "  appimagetool failed"
    else
      "$tool" "$appdir" "build/OpenBible-$ver-x86_64.AppImage" 2>&1 || \
      echo "  appimagetool failed"
    fi
    if [ -f "build/OpenBible-$ver-x86_64.AppImage" ]; then
      if $VERSIONED && [ -n "$VERSION" ]; then
        mkdir -p "$OUTPUT_DIR"
        cp "build/OpenBible-$ver-x86_64.AppImage" "$OUTPUT_DIR/"
      fi
      echo "  AppImage: build/OpenBible-$ver-x86_64.AppImage"
    else
      echo "  AppImage creation failed"
    fi

  else
    if $VERSIONED && [ -n "$VERSION" ]; then
      cp -r "$bundle" "$OUTPUT_DIR/linux-bundle-$VERSION" 2>/dev/null || true
    fi
  fi
}

build_web() {
  echo ""
  echo "=========================================="
  echo "  Building Web"
  echo "=========================================="
  flutter build web --release --pwa-strategy=none -v $VERSION_ARGS
  if $VERSIONED && [ -n "$VERSION" ]; then
    cp -r build/web "$OUTPUT_DIR/web-$VERSION" 2>/dev/null || true
  fi
}

build_windows() {
  echo ""
  echo "=========================================="
  echo "  Building Windows"
  echo "=========================================="
  flutter build windows --release -v $VERSION_ARGS
  local release_dir="build/windows/x64/runner/Release"
  local ver="${VERSION:-1.0.0}"

  if command -v iscc &>/dev/null; then
    echo "  Compiling Inno Setup installer..."
    iscc \
      "/dAppVersion=$ver" \
      "/dAppSourceDir=$release_dir" \
      "/dAppOutputDir=$OUTPUT_DIR" \
      "openbible.iss"
  else
    echo "  iscc not found. Copying release directory instead."
    if $VERSIONED && [ -n "$VERSION" ]; then
      cp -r "$release_dir" "$OUTPUT_DIR/windows-release-$VERSION" 2>/dev/null || true
    fi
  fi
}

build_macos() {
  echo ""
  echo "=========================================="
  echo "  Building macOS"
  echo "=========================================="
  flutter build macos --release -v $VERSION_ARGS
  if $VERSIONED && [ -n "$VERSION" ]; then
    cp -r build/macos/Build/Products/Release "$OUTPUT_DIR/macos-release-$VERSION" 2>/dev/null || true
  fi
}

case "$PLATFORM" in
  android)
    build_android
    ;;
  ios)
    build_ios
    ;;
  linux)
    build_linux
    ;;
  web)
    build_web
    ;;
  windows)
    build_windows
    ;;
  macos)
    build_macos
    ;;
  all)
    build_linux
    build_web
    build_windows
    build_macos
    build_android
    build_ios
    ;;
  *)
    echo "Unknown platform: $PLATFORM"
    echo "Valid platforms: android, ios, linux, web, windows, macos, all"
    exit 1
    ;;
esac

echo ""
echo "=== Build complete ==="
