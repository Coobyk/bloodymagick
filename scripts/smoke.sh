#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
BIN=${BIN:-"$ROOT/bin/bloodymagick"}
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

"$BIN" -version
"$BIN" -size 32x24 gradient:white-black "$TMP/gradient.png"
"$BIN" "$TMP/gradient.png" -resize 16x16 -rotate 90 -negate "$TMP/result.png"
"$BIN" identify -format '%m %wx%h' "$TMP/result.png" > "$TMP/identify.txt"
test "$(cat "$TMP/identify.txt")" = "PNG 12x16"
"$BIN" "$TMP/gradient.png" -blur 0x2 "$TMP/blur.jpg"
"$BIN" compare "$TMP/gradient.png" "$TMP/gradient.png" >/dev/null
echo "smoke: ok"
