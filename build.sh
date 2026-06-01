#!/usr/bin/env bash
set -e

VERSION=""
VERSIONED=false
PLATFORM=""
ANDROID_ARGS="--release --obfuscate --split-debug-info=build/debug-info --tree-shake-icons -v"

usage() {
  echo "Usage: $0 <platform> [-v <version>]"
  echo ""
  echo "Platforms: android, ios, linux, web, windows, macos, all"
  echo ""
  echo "Options:"
  echo "  -v, --version <version>  Build with versioned output (e.g. 1.0.2+3)"
  echo "  -h, --help               Show this help message"
  echo ""
  echo "Examples:"
  echo "  $0 linux"
  echo "  $0 android -v 1.0.2+3"
  echo "  $0 all"
  exit 0
}

if [ $# -eq 0 ]; then
  usage
fi

PLATFORM="${1:-all}"
shift

while [ $# -gt 0 ]; do
  case "$1" in
    -v|--version)
      VERSIONED=true
      VERSION="$2"
      shift 2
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
  VERSION_ARGS="--build-name=$VERSION --build-number=$(echo $VERSION | cut -d+ -f2)"
else
  VERSION_ARGS=""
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
  echo ""
  echo "=========================================="
  echo "  Building AAB"
  echo "=========================================="
  flutter build appbundle $ANDROID_ARGS $VERSION_ARGS
  if $VERSIONED && [ -n "$VERSION" ]; then
    cp build/app/outputs/flutter-apk/app-release.apk "$OUTPUT_DIR/openbible-$VERSION.apk" 2>/dev/null || true
    cp build/app/outputs/bundle/release/app-release.aab "$OUTPUT_DIR/openbible-$VERSION.aab" 2>/dev/null || true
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

build_linux() {
  echo ""
  echo "=========================================="
  echo "  Building Linux"
  echo "=========================================="
  flutter build linux --release -v $VERSION_ARGS
  if $VERSIONED && [ -n "$VERSION" ]; then
    cp -r build/linux/x64/release/bundle "$OUTPUT_DIR/linux-bundle-$VERSION" 2>/dev/null || true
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
  if $VERSIONED && [ -n "$VERSION" ]; then
    cp -r build/windows/x64/runner/Release "$OUTPUT_DIR/windows-release-$VERSION" 2>/dev/null || true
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
