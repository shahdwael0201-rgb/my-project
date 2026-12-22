#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
ANDROID_DIR="$ROOT_DIR/android"
BUILD_DIR="$ANDROID_DIR/build"
OUT_APK="$ROOT_DIR/stardrift.apk"

SDK_ROOT="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/usr/local/lib/android/sdk}}"
BUILD_TOOLS="$SDK_ROOT/build-tools/35.0.0"
PLATFORM_JAR="$SDK_ROOT/platforms/android-35/android.jar"

if [[ -d "/usr/lib/jvm/temurin-17-jdk-amd64" ]]; then
  JAVA_BIN="/usr/lib/jvm/temurin-17-jdk-amd64/bin"
else
  JAVA_BIN="$(dirname "$(command -v javac)")"
fi

AAPT2="$BUILD_TOOLS/aapt2"
D8="$BUILD_TOOLS/d8"
ZIPALIGN="$BUILD_TOOLS/zipalign"
APKSIGNER="$BUILD_TOOLS/apksigner"
JAVAC="$JAVA_BIN/javac"
KEYTOOL="$JAVA_BIN/keytool"

KEYSTORE="$ANDROID_DIR/stardrift-debug.keystore"
KEY_ALIAS="stardrift"
KEY_PASS="stardrift123"

echo "==> Cleaning build directory"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR/compiled_res" "$BUILD_DIR/gen" "$BUILD_DIR/classes" "$BUILD_DIR/dex" "$BUILD_DIR/assets"

echo "==> Copying single-file game into assets"
cp "$ROOT_DIR/index.html" "$BUILD_DIR/assets/index.html"

echo "==> Compiling Android resources with aapt2"
"$AAPT2" compile --dir "$ANDROID_DIR/res" -o "$BUILD_DIR/compiled_res/resources.zip"

echo "==> Linking resources & generating R.java"
"$AAPT2" link \
  -o "$BUILD_DIR/unaligned.apk" \
  -I "$PLATFORM_JAR" \
  --manifest "$ANDROID_DIR/AndroidManifest.xml" \
  -A "$BUILD_DIR/assets" \
  --java "$BUILD_DIR/gen" \
  --auto-add-overlay \
  "$BUILD_DIR/compiled_res/resources.zip"

echo "==> Compiling Java sources"
mapfile -t JAVA_FILES < <(find "$ANDROID_DIR/src" "$BUILD_DIR/gen" -name '*.java')
"$JAVAC" \
  --release 11 \
  -classpath "$PLATFORM_JAR" \
  -d "$BUILD_DIR/classes" \
  "${JAVA_FILES[@]}"

echo "==> Converting bytecode to DEX with d8"
mapfile -t CLASS_FILES < <(find "$BUILD_DIR/classes" -name '*.class')
"$D8" \
  --lib "$PLATFORM_JAR" \
  --min-api 24 \
  --output "$BUILD_DIR/dex" \
  "${CLASS_FILES[@]}"

echo "==> Packaging classes.dex into APK"
python3 - <<PY
import zipfile
with zipfile.ZipFile("$BUILD_DIR/unaligned.apk", "a", compression=zipfile.ZIP_DEFLATED) as zf:
    zf.write("$BUILD_DIR/dex/classes.dex", "classes.dex")
PY

echo "==> Aligning APK with zipalign"
"$ZIPALIGN" -p -f 4 "$BUILD_DIR/unaligned.apk" "$BUILD_DIR/aligned.apk"

if [[ ! -f "$KEYSTORE" ]]; then
  echo "==> Generating debug signing keystore"
  "$KEYTOOL" -genkeypair \
    -v \
    -keystore "$KEYSTORE" \
    -storepass "$KEY_PASS" \
    -keypass "$KEY_PASS" \
    -alias "$KEY_ALIAS" \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -dname "CN=STARDRIFT,O=STARDRIFT Game,C=US" >/dev/null 2>&1
fi

echo "==> Signing APK (v1 + v2 + v3)"
"$APKSIGNER" sign \
  --ks "$KEYSTORE" \
  --ks-pass "pass:$KEY_PASS" \
  --key-pass "pass:$KEY_PASS" \
  --ks-key-alias "$KEY_ALIAS" \
  --v1-signing-enabled true \
  --v2-signing-enabled true \
  --v3-signing-enabled true \
  --out "$OUT_APK" \
  "$BUILD_DIR/aligned.apk"

echo "==> Verifying signed APK"
"$APKSIGNER" verify --verbose --print-certs "$OUT_APK"
rm -f "$OUT_APK.idsig"
ls -lh "$OUT_APK"
echo "==> Done: $OUT_APK"
