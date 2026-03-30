#!/usr/bin/env bash

set -e
# If flutter directory already exists, update it; otherwise clone it
if [ -d flutter ]; then
  echo "flutter directory exists — updating"
  cd flutter
  git fetch --all
  git reset --hard origin/stable
  cd ..
else
  git clone --depth=1 -b stable https://github.com/flutter/flutter.git flutter
fi
export PATH="$PATH:$(pwd)/flutter/bin"

flutter doctor
flutter config --enable-web
flutter pub get
flutter build web
