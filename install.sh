#!/usr/bin/env bash
# Usage: ./install.sh <fire-tv-ip> [game.iso ...]     (needs adb)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
[ $# -ge 1 ] || { sed -n 2p "$0"; exit 1; }
DEV="$1:5555"; shift
PKG=com.virtualapplications.play
adb connect "$DEV"   # accept the prompt on the TV
adb -s "$DEV" wait-for-device
prop() { adb -s "$DEV" shell getprop "$1" | tr -d '\r'; }
echo "Model: $(prop ro.product.model)  Android: $(prop ro.build.version.release)  ABIs: $(prop ro.product.cpu.abilist)"
adb -s "$DEV" install -r -g "$ROOT/ps2-firetv.apk"
# First launch lets the app create its own games folder
adb -s "$DEV" shell am start -n "$PKG/.MainActivity"
GAMES="/sdcard/Android/data/$PKG/files/games"
for _ in $(seq 30); do
  [ "$(adb -s "$DEV" shell "[ -d $GAMES ] && echo yes" | tr -d '\r')" = yes ] && break
  sleep 1
done
for game in "$@"; do
  adb -s "$DEV" push "$game" "$GAMES/"
done
