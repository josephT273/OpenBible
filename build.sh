#!/usr/bin/env bash
set -e

ANDROID_ARGS="--release --obfuscate --split-debug-info=build/debug-info --tree-shake-icons"

echo "=== Building APK (all architectures) ==="
flutter build apk $ANDROID_ARGS

echo "=== Building AAB ==="
flutter build appbundle $ANDROID_ARGS
