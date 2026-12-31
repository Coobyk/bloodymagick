#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
BIN=${BIN:-"$ROOT/bin/bloodymagick"}
IMAGEMAGICK=${IMAGEMAGICK_BIN:-magick}
FIXTURES=${FIXTURES_DIR:-"$ROOT/spec/assets/fixtures"}

if ! command -v "$IMAGEMAGICK" >/dev/null 2>&1; then
  echo "SKIP: ImageMagick command '$IMAGEMAGICK' not found (set IMAGEMAGICK_BIN)" >&2
  exit 0
fi
if [ ! -x "$BIN" ]; then
  echo "byte parity: missing executable $BIN (run make build)" >&2
  exit 1
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/blood" "$TMP/im" "$TMP/work"
cp "$FIXTURES"/* "$TMP/work/"
cd "$TMP/work"

# Shared PNG with transparent pixels, generated once and read by both tools.
"$BIN" -size 8x8 xc:red -transparent red transparent.png

passed=0
failed=0

compare_files() {
  local name=$1
  local blood_path=$2
  local im_path=$3
  if [ ! -f "$blood_path" ] || [ ! -f "$im_path" ]; then
    echo "FAIL missing output: $name" >&2
    failed=$((failed + 1))
    return 0
  fi
  if cmp -s "$blood_path" "$im_path"; then
    echo "PASS byte-identical: $name"
    passed=$((passed + 1))
    return 0
  fi
  echo "FAIL byte mismatch: $name" >&2
  cmp -l "$blood_path" "$im_path" | head -5 >&2 || true
  failed=$((failed + 1))
}

run_case() {
  local name=$1
  shift
  if "$BIN" "$@" "$TMP/blood/$name" && "$IMAGEMAGICK" "$@" "$TMP/im/$name"; then
    compare_files "$name" "$TMP/blood/$name" "$TMP/im/$name"
  else
    echo "FAIL command failed: $name" >&2
    failed=$((failed + 1))
  fi
}

run_prefixed_case() {
  local name=$1
  local prefix=$2
  shift 2
  if "$BIN" "$@" "$prefix:$TMP/blood/$name" && "$IMAGEMAGICK" "$@" "$prefix:$TMP/im/$name"; then
    compare_files "$name" "$TMP/blood/$name" "$TMP/im/$name"
  else
    echo "FAIL command failed: $name" >&2
    failed=$((failed + 1))
  fi
}

# Canonical 8-bit PNM, raw sample, text, bitmap, and uncompressed containers.
for stem in solid-red checker; do
  run_case "$stem.ppm" "$stem.png" -depth 8
  run_case "$stem.pgm" "$stem.png" -depth 8
  run_case "$stem.pbm" "$stem.png" -depth 8
  run_case "$stem.pam" "$stem.png" -depth 8
  run_case "$stem.txt" "$stem.png" -depth 8
  run_case "$stem.xpm" "$stem.png" -depth 8
  run_case "$stem.xbm" "$stem.png" -depth 8
  run_case "$stem.bmp" "$stem.png" -depth 8
  run_case "$stem.tga" "$stem.png" -depth 8
  run_case "$stem.tiff" "$stem.png" -depth 8
  run_case "$stem.sun" "$stem.png" -depth 8
  run_case "$stem.pcx" "$stem.png" -depth 8
  run_case "$stem.ff" "$stem.png" -depth 8
  run_case "$stem.ico" "$stem.png" -depth 8
  run_case "$stem.viff" "$stem.png" -depth 8
  run_case "$stem.gif" "$stem.png" -depth 8
  run_case "$stem.bgr" "$stem.png" -depth 8
  run_case "$stem.bgra" "$stem.png" -depth 8
  run_case "$stem.graya" "$stem.png" -depth 8
  run_case "$stem.rgbo" "$stem.png" -depth 8
  run_case "$stem-strip.png" "$stem.png" -strip -define png:compression-level=0 -define png:filter=0
done
run_prefixed_case solid.bmp2 bmp2 solid-red.png -depth 8
run_prefixed_case solid.bmp3 bmp3 solid-red.png -depth 8
run_prefixed_case checker.bmp2 bmp2 checker.png -depth 8
run_prefixed_case checker.bmp3 bmp3 checker.png -depth 8
run_case photo-like.bmp photo-like.jpg -depth 8
run_case photo-like.tga photo-like.jpg -depth 8
run_case photo-like.tiff photo-like.jpg -depth 8
run_case photo-like.sun photo-like.jpg -depth 8
run_case photo-like.pcx photo-like.jpg -depth 8
run_case photo-like.ff photo-like.jpg -depth 8
run_case photo-like.ico photo-like.jpg -depth 8
run_case photo-like.viff photo-like.jpg -depth 8
run_case photo-like.bgr photo-like.jpg -depth 8
run_case photo-like.bgra photo-like.jpg -depth 8
run_case photo-like.graya photo-like.jpg -depth 8
run_case photo-like.rgbo photo-like.jpg -depth 8
run_case photo-like.psd photo-like.jpg -depth 8 -compress none
run_case photo-like.png photo-like.jpg -strip -define png:compression-level=0 -define png:filter=0
run_case solid.psd solid-red.png -depth 8 -compress none
run_case solid.yuv solid-red.png -depth 8
run_case negate.bmp checker.png -negate -depth 8
run_case negate.tga checker.png -negate -depth 8
run_case negate.tiff checker.png -negate -depth 8
run_case negate.pcx checker.png -negate -depth 8
run_case negate.sun checker.png -negate -depth 8
run_case negate.png checker.png -negate -strip -define png:compression-level=0 -define png:filter=0
run_case rotate-strip.png checker.png -rotate 90 -strip -define png:compression-level=0 -define png:filter=0
run_case crop-strip.png checker.png -crop 20x20+10+10 +repage -strip -define png:compression-level=0 -define png:filter=0

run_case solid-red.rgb solid-red.png -depth 8
run_case solid-red.rgba solid-red.png -depth 8
run_case solid-red.gray solid-red.png -depth 8

# QOI has a canonical chunk stream; these exercise both decode/encode and
# deterministic pixel operations.
run_case solid-red.qoi solid-red.png
run_case checker.qoi checker.png
run_case photo-like.qoi photo-like.jpg
run_case transparent.qoi transparent.png
run_case checker-rotate90.qoi checker.png -rotate 90
run_case checker-rotate180.qoi checker.png -rotate 180
run_case checker-rotate270.qoi checker.png -rotate 270
run_case checker-flip.qoi checker.png -flip
run_case checker-flop.qoi checker.png -flop
run_case checker-flipflop.qoi checker.png -flip -flop
run_case checker-transpose.qoi checker.png -transpose
run_case checker-transverse.qoi checker.png -transverse
run_case checker-crop.qoi checker.png -crop 20x20+10+10 +repage
run_case checker-crop-center.qoi checker.png -gravity Center -crop 32x32+0+0 +repage
run_case checker-negate.qoi checker.png -negate
run_case checker-threshold.qoi checker.png -threshold 50%
run_case checker-solarize.qoi checker.png -solarize 50%
run_case checker-level.qoi checker.png -level 10%,90%
run_case checker-gamma.qoi checker.png -gamma 1.2
run_case checker-normalize.qoi checker.png -normalize
run_case checker-auto-level.qoi checker.png -auto-level
run_case checker-brightness-contrast.qoi checker.png -brightness-contrast 10x20
run_case checker-modulate.qoi checker.png -modulate 110,80,120
run_case checker-colorize.qoi checker.png -fill red -colorize 20%
run_case checker-alpha.qoi checker.png -alpha extract
run_case checker-alpha-off.qoi checker.png -alpha off
run_case checker-opaque.qoi checker.png -fill red -opaque blue
run_case checker-transparent.qoi checker.png -transparent blue
run_case checker-gray.qoi checker.png -colorspace Gray
run_case checker-resize.qoi solid-red.png -resize 32x32
run_case checker-sample.qoi checker.png -sample 50%
run_case checker-extent.qoi checker.png -background blue -gravity Center -extent 80x80
run_case checker-trim.qoi bordered.png -trim +repage
run_case checker-shave.qoi checker.png -shave 4x4
run_case checker-border.qoi checker.png -border 4x4
run_case checker-roll.qoi checker.png -roll +10+20
run_case checker-append-h.qoi checker.png checker.png +append
run_case checker-append-v.qoi solid-red.png checker.png -append
run_case checker-append-mix.qoi solid-red.png checker.png +append
run_case checker-composite.qoi solid-red.png checker.png -gravity Center -compose Over -composite
run_case checker-chain.qoi checker.png -fill red -opaque blue -negate -rotate 90
run_case compose-plus.qoi solid-red.png checker.png -compose Plus -composite
run_case compose-darken.qoi solid-red.png checker.png -compose Darken -composite
run_case compose-difference.qoi solid-red.png checker.png -compose Difference -composite
run_case compose-lighten.qoi solid-red.png checker.png -compose Lighten -composite
run_case compose-multiply.qoi solid-red.png checker.png -compose Multiply -composite
run_case compose-overlay.qoi solid-red.png checker.png -compose Overlay -composite
run_case compose-screen.qoi solid-red.png checker.png -compose Screen -composite

run_case checker-rotate90.ppm checker.png -rotate 90 -depth 8
run_case checker-flatten.ppm solid-red.png checker.png -background red -flatten -depth 8
run_case checker-alphaopaque.ppm checker.png -alpha opaque -depth 8
run_case checker-alphaoff.ppm checker.png -alpha off -depth 8

"$IMAGEMAGICK" -size 16x16 gradient:'#102030'-'#f0e0d0' -depth 16 "$TMP/work/sixteen.ppm"
"$IMAGEMAGICK" -size 8x8 xc:'#335577' -depth 16 "$TMP/work/base16.ppm"
"$IMAGEMAGICK" -size 8x8 xc:'#aa8844' -depth 16 "$TMP/work/over16.ppm"
"$IMAGEMAGICK" "$TMP/work/sixteen.ppm" -depth 16 "$TMP/work/sixteen-in.tiff"
run_case sixteen-resize.ppm sixteen.ppm -resize 150% -negate -colorspace Gray
run_case sixteen-modulate.ppm sixteen.ppm -modulate 110,80,120
run_case sixteen-compose.ppm base16.ppm over16.ppm -gravity Center -compose Multiply -composite
run_case sixteen-tiff.ppm sixteen.ppm -resize 125% -gamma 1.2
run_case sixteen-tiff-out.ppm sixteen-in.tiff -resize 150% -negate

"$IMAGEMAGICK" -size 11x7 gradient:'#0a2030'-'#f0c090' -depth 16 "$TMP/work/g16.ppm"
"$IMAGEMAGICK" -size 11x7 gradient:'#102030'-'#e0a060' -alpha set -channel A -evaluate set 70% +channel -depth 16 "$TMP/work/a16.pam"
"$IMAGEMAGICK" "$TMP/work/g16.ppm" -colorspace Gray -depth 16 "$TMP/work/gray16.pgm"
"$IMAGEMAGICK" -size 11x7 xc:'#446688' -depth 16 "$TMP/work/b16.ppm"
"$IMAGEMAGICK" -size 11x7 xc:'#ccaa88' -depth 16 "$TMP/work/o16.ppm"
"$IMAGEMAGICK" "$TMP/work/g16.ppm" -strip -define png:compression-level=0 -define png:filter=0 "$TMP/work/png16-in.png"

for f in point box triangle hermite hann hamming blackman gaussian quadratic cubic catrom mitchell lanczos lanczossharp lanczos2 sinc bartlett; do
  run_case "g16-filter-$f.ppm" g16.ppm -filter "$f" -resize 7x9
done
run_case g16-resize-pct.ppm g16.ppm -resize 150%
run_case g16-resize-fill.ppm g16.ppm -resize 20x20^
run_case g16-resize-exact.ppm g16.ppm -resize 9x17!
run_case g16-resize-shrink.ppm g16.ppm -resize 8x8\>
run_case g16-resize-grow.ppm g16.ppm -resize 30x30\<
run_case g16-sample.ppm g16.ppm -sample 7x5

run_case g16-crop.ppm g16.ppm -crop 7x5+2+1 +repage
run_case g16-extent.ppm g16.ppm -background '#123456' -gravity Center -extent 15x11
run_case g16-flip.ppm g16.ppm -flip
run_case g16-flop.ppm g16.ppm -flop
run_case g16-transpose.ppm g16.ppm -transpose
run_case g16-transverse.ppm g16.ppm -transverse
run_case g16-rotate90.ppm g16.ppm -rotate 90
run_case g16-rotate180.ppm g16.ppm -rotate 180
run_case g16-rotate270.ppm g16.ppm -rotate 270
run_case g16-shave.ppm g16.ppm -shave 2x1
run_case g16-border.ppm g16.ppm -bordercolor '#224466' -border 3x2
run_case g16-roll.ppm g16.ppm -roll +3-2
run_case g16-chop.ppm g16.ppm -chop 3x2+2+1
run_case g16-splice.ppm g16.ppm -background '#102030' -splice 3x2+2+1

run_case g16-negate.ppm g16.ppm -negate
run_case g16-threshold.ppm g16.ppm -threshold 37%
run_case g16-gamma.ppm g16.ppm -gamma 1.3
run_case g16-level.ppm g16.ppm -level 12%,87%
run_case g16-brightness-contrast.ppm g16.ppm -brightness-contrast 7x17
run_case g16-modulate.ppm g16.ppm -modulate 110,80,120
run_case g16-solarize.ppm g16.ppm -solarize 42%
run_case g16-colorize.ppm g16.ppm -fill '#ff8040' -colorize 33%
run_case g16-opaque.ppm g16.ppm -fill '#ff0000' -opaque '#808080'
run_case g16-transparent.ppm g16.ppm -transparent '#808080'
run_case g16-alpha-extract.ppm a16.pam -alpha extract
run_case g16-contrast-stretch.ppm g16.ppm -contrast-stretch 0x0
run_case g16-black-threshold.ppm g16.ppm -black-threshold 30%
run_case g16-white-threshold.ppm g16.ppm -white-threshold 70%
run_case g16-clamp.ppm g16.ppm -clamp
run_case g16-color-matrix.ppm g16.ppm -color-matrix '0.8 0.1 0.1 0.1 0.8 0.1 0.1 0.1 0.8'
run_case g16-evaluate.ppm g16.ppm -evaluate Multiply 0.75
run_case g16-function.ppm g16.ppm -function Polynomial 0.5,0.5
run_case g16-grayscale.ppm g16.ppm -grayscale Average
run_case g16-channel-negate.ppm g16.ppm -channel R -negate

for mode in Over Copy Multiply Screen Overlay Darken Lighten Difference Subtract Blend Dissolve Divide Threshold Xor LinearDodge LinearBurn ColorDodge ColorBurn HardLight Exclusion; do
  run_case "g16-compose-$mode.ppm" b16.ppm o16.ppm -compose "$mode" -composite
done
run_case g16-flatten.ppm g16.ppm b16.ppm -background red -flatten
run_case g16-append-h.ppm g16.ppm b16.ppm +append
run_case g16-append-v.ppm g16.ppm b16.ppm -append
run_case g16-append-gravity.ppm g16.ppm b16.ppm -gravity SouthEast -background blue +append
run_case g16-eval-seq-add.ppm g16.ppm g16.ppm -evaluate-sequence Add
run_case g16-eval-seq-mul.ppm g16.ppm g16.ppm -evaluate-sequence Multiply
run_case g16-eval-seq-mean.ppm g16.ppm g16.ppm -evaluate-sequence Mean
run_case g16-eval-seq-median.ppm g16.ppm g16.ppm g16.ppm -evaluate-sequence Median

run_case g16-out.ppm g16.ppm
run_case g16-out.tiff g16.ppm
run_case g16-out-lzw.tiff g16.ppm -compress lzw
run_case g16-out-gray.tiff gray16.pgm
run_case g16-out-alpha.tiff a16.pam
run_case g16-out.pgx g16.ppm
run_case g16-out.pam a16.pam
run_case g16-out.ff g16.ppm
run_case g16-out.png g16.ppm -strip -define png:compression-level=0 -define png:filter=0
run_case g16-multi.tiff g16.ppm b16.ppm
run_case g16-multi-lzw.tiff g16.ppm b16.ppm -compress lzw
run_case g16-png-in.ppm png16-in.png -resize 150%
run_case g16-depth8.ppm g16.ppm -depth 8

run_case rare-sct.ppm rare-sct.sct
run_case rare-rla.ppm rare-rla.rla
run_case rare-dcm.ppm rare-dcm.dcm
"$IMAGEMAGICK" "$TMP/work/checker.png" "$TMP/work/rare-pdb.pdb"
run_case rare-pdb.ppm rare-pdb.pdb
"$IMAGEMAGICK" "$TMP/work/checker.png" "$TMP/work/rare-dcx.dcx"
run_case rare-dcx.ppm rare-dcx.dcx

"$BIN" identify -format '%f %m %wx%h %z\n' g16.ppm "$TMP/blood/g16-out.tiff" > "$TMP/blood/identify16.txt"
"$IMAGEMAGICK" identify -format '%f %m %wx%h %z\n' g16.ppm "$TMP/im/g16-out.tiff" > "$TMP/im/identify16.txt"
compare_files identify16-format.txt "$TMP/blood/identify16.txt" "$TMP/im/identify16.txt"

# Text output from identify must also be byte-identical.
"$BIN" identify -format '%f %m %wx%h\n' checker.png > "$TMP/blood/identify.txt"
"$IMAGEMAGICK" identify -format '%f %m %wx%h\n' checker.png > "$TMP/im/identify.txt"
compare_files identify-format.txt "$TMP/blood/identify.txt" "$TMP/im/identify.txt"

echo "byte parity: $passed passed, $failed failed"
test "$failed" -eq 0
