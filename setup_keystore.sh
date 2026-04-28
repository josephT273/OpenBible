#!/usr/bin/env bash
# setup_keystore.sh — Generate Android release keystore and key.properties
# Run once after cloning: bash setup_keystore.sh

set -e

KEYSTORE_DIR="android/app"
KEYSTORE_FILE="$KEYSTORE_DIR/release.keystore"
KEY_PROPERTIES="android/key.properties"

echo "=== OpenBible Android Keystore Setup ==="

# Prompt for values
read -p "Key alias       [openbible]: " KEY_ALIAS
KEY_ALIAS="${KEY_ALIAS:-openbible}"

read -s -p "Key password    (min 6 chars): " KEY_PASSWORD
echo
read -s -p "Store password  (min 6 chars): " STORE_PASSWORD
echo

read -p "Your name       [OpenBible Dev]: " DNAME_CN
DNAME_CN="${DNAME_CN:-OpenBible Dev}"

read -p "Organization    [OpenBible]: " DNAME_O
DNAME_O="${DNAME_O:-OpenBible}"

read -p "Country code    [US]: " DNAME_C
DNAME_C="${DNAME_C:-US}"

# Generate keystore
keytool -genkeypair \
  -v \
  -keystore "$KEYSTORE_FILE" \
  -alias "$KEY_ALIAS" \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -storepass "$STORE_PASSWORD" \
  -keypass "$KEY_PASSWORD" \
  -dname "CN=$DNAME_CN, O=$DNAME_O, C=$DNAME_C"

# Write key.properties (relative path from android/ directory)
cat > "$KEY_PROPERTIES" <<EOF
storePassword=$STORE_PASSWORD
keyPassword=$KEY_PASSWORD
keyAlias=$KEY_ALIAS
storeFile=app/release.keystore
EOF

echo ""
echo "✅ Keystore created at: $KEYSTORE_FILE"
echo "✅ key.properties written to: $KEY_PROPERTIES"
echo ""
echo "⚠️  Add these to .gitignore (already should be):"
echo "   android/key.properties"
echo "   android/app/release.keystore"
echo ""
echo "Now run: flutter build apk --release"
