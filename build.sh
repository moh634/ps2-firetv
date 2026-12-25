#!/usr/bin/env bash
# Builds a signed, 32-bit (armeabi-v7a) Play! APK for Fire TV. Linux, JDK 17+.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
export ANDROID_HOME="${ANDROID_HOME:-$ROOT/android-sdk}"
SDKM="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"
KEYSTORE="$ROOT/firetv.keystore"

if [ ! -x "$SDKM" ]; then
  tmp="$(mktemp -d)"
  curl -fSL --retry 3 -o "$tmp/t.zip" https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
  unzip -q "$tmp/t.zip" -d "$tmp"
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  mv "$tmp/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
  rm -rf "$tmp"
fi
# "yes" gets SIGPIPE when sdkmanager is done, which must not fail the script
(yes || true) | "$SDKM" --licenses >/dev/null
"$SDKM" "platform-tools" "platforms;android-35" "build-tools;35.0.0" "ndk;29.0.14206865" "cmake;3.31.1" >/dev/null

# Local signing key. Keep it: updates must be signed with the same key.
[ -f "$KEYSTORE" ] || keytool -genkeypair -keystore "$KEYSTORE" -storepass firetv -keypass firetv \
  -alias firetv -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=PS2 Fire TV local build"

# Original emulator source, at the version the patches were made for
PLAY_COMMIT=fcca0c4ad8dc6cbc4f182194a067247a9c564f7c
if [ ! -d "$ROOT/Play" ]; then
  git clone https://github.com/jpd002/Play-.git "$ROOT/Play.tmp"
  git -C "$ROOT/Play.tmp" checkout -q -b firetv "$PLAY_COMMIT"
  git -C "$ROOT/Play.tmp" -c user.name=build -c user.email=build@localhost am --keep-cr "$ROOT"/patches/*.patch
  git -C "$ROOT/Play.tmp" submodule update --init --recursive
  mv "$ROOT/Play.tmp" "$ROOT/Play"
fi

cd "$ROOT/Play/build_android"
./gradlew --console=plain assembleRelease -PplayAbis=armeabi-v7a \
  -PPLAY_RELEASE_STORE_FILE="$KEYSTORE" -PPLAY_RELEASE_STORE_PASSWORD=firetv \
  -PPLAY_RELEASE_KEY_ALIAS=firetv -PPLAY_RELEASE_KEY_PASSWORD=firetv
cp build/outputs/apk/release/Play-release.apk "$ROOT/ps2-firetv.apk"
echo "Built $ROOT/ps2-firetv.apk"
