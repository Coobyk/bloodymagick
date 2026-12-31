# Parity test plan

## Fixtures

Generate deterministic fixtures under `spec/assets/fixtures/` (or a temp directory in tests):

1. `solid-red.png` — 64x64 RGBA `#ff0000ff`.
2. `checker.png` — 64x64 four-color checkerboard with one transparent tile.
3. `gradient.png` — 128x96 horizontal RGB gradient.
4. `photo-like.jpg` — 96x64 deterministic smooth color field, JPEG quality 90.
5. `icon.svg` — a simple two-shape SVG with stroke and fill.
6. `gray.pgm`, `rgb.ppm` — small PNM inputs.
7. `anim.gif` — two-frame animation (first frame used unless extended).

Fixture generation is deterministic and checked into `spec/assets/fixtures/` when small.

## Core checks

| ID | Scenario | Command | Acceptance |
|---|---|---|---|
| F01 | PNG identify | `identify -format '%f %m %wx%h' solid-red.png` | Exact string |
| F02 | PNG→JPEG | `magick solid-red.png out.jpg` | Same dimensions; center color within ΔE/8-bit tolerance 4 |
| F03 | Resize fit | `magick checker.png -resize 32x32 out.png` | 32x32, alpha corners preserved |
| F04 | Resize fill | `magick checker.png -resize 32x32^ out.png` | 32x32 |
| F05 | Crop + gravity | `magick checker.png -gravity Center -crop 32x32+0+0 out.png` | 32x32 center pixel asserted |
| F06 | Rotate 90 | `magick checker.png -rotate 90 out.png` | Exact pixel permutation |
| F07 | Flip/flop | `magick checker.png -flip -flop out.png` | Exact pixel permutation |
| F08 | Grayscale | `magick gradient.png -colorspace Gray out.png` | R=G=B; luma within ±1 |
| F09 | Negate | `magick solid-red.png -negate out.png` | Exact cyan `#00ffffff` |
| F10 | Threshold | `magick gradient.png -threshold 50% out.png` | Only black/white pixels |
| F11 | Sepia | `magick photo-like.jpg -sepia-tone 80% out.png` | Matches reference within tolerance 8 |
| F12 | Blur | `magick checker.png -blur 0x3 out.png` | Dimensions same; smooth transition, reference within tolerance 8 |
| F13 | Trim | `magick bordered.png -trim out.png` | Cropped to content bounds |
| F14 | Extent | `magick checker.png -background blue -gravity Center -extent 80x80 out.png` | 80x80 with blue frame |
| F15 | Append | `magick a.png b.png +append out.png` | Width = sum, height = max |
| F16 | Composite over | `magick base.png overlay.png -composite out.png` | Reference within tolerance 2 |
| F17 | Canvas | `magick -size 16x16 xc:'#336699' out.png` | Exact solid pixels |
| F18 | Gradient | `magick -size 16x16 gradient:white-black out.png` | Top white, bottom black |
| F19 | SVG input | `magick icon.svg -resize 32x32 out.png` | Non-blank, dimensions 32x32 |
| F20 | Opaque | `magick checker.png -fill red -opaque blue out.png` | Matching pixels replaced |
| F21 | Alpha | `magick checker.png -alpha extract out.png` | Grayscale alpha mask |
| F22 | Identify escapes | `identify -format '%m %w %h %z' out.png` | Exact values |
| F23 | Mogrifiy | `mogrify -resize 16x16 copy.png` | File changed in place |
| F24 | Compare equal/different | `compare a.png a.png`; `compare a.png b.png` | Exit 0 / 1 and AE count |
| F25 | Format errors | `magick missing.png out.png`; `magick a.xyz out.png` | Exit 1, clear stderr |

## Pixel comparison rules

- Lossless-to-lossless operations: exact RGBA pixel equality except where ImageMagick and the Blood codec differ in rounding during convolution; those use max channel delta <= 8 and mean delta <= 2.
- JPEG encoding/decoding: dimensions exact; mean channel delta <= 6; alpha ignored.
- Metadata fields: exact except `%b` (byte size), which may differ because encoders are different implementations.

## Byte-identical acceptance tests

Canonical outputs must match upstream ImageMagick byte-for-byte, verified with
`cmp`, not just decoded pixels:

| ID | Command | Format | Acceptance |
|---|---|---|---|
| B01 | `magick solid-red.png -depth 8 out.ppm` / `.pgm` / `.pbm` / `.pam` | PNM family | Byte-identical |
| B02 | `magick checker.png -rotate 90 -depth 8 out.ppm` | PPM | Byte-identical |
| B03 | `magick solid-red.png -depth 8 out.rgb` / `.rgba` / `.gray` | Raw | Byte-identical |
| B04 | `magick INPUT -depth 8 out.qoi` | QOI | Byte-identical |
| B05 | deterministic operations (`-rotate`, `-flip`, `-flop`, `-transpose`, `-transverse`, `-crop`, `-negate`, `-threshold`, `-solarize`, `-level`, `-gamma`, `-normalize`, `-auto-level`, `-brightness-contrast`, `-modulate`, `-colorize`, `-alpha`, `-opaque`, `-transparent`, `-colorspace Gray`, solid `-resize`, `-sample`, `-extent`, `-trim`, `-shave`, `-border`, `-roll`, `-append`, `-composite`) to QOI | QOI | Byte-identical |
| B06 | `magick INPUT -depth 8 out.bmp` / `.bmp2` / `.bmp3` / `.tga` / `.tiff` / `.sun` / `.pcx` / `.ff` / `.ico` / `.viff` | Bitmap containers | Byte-identical |
| B07 | `magick INPUT -depth 8 out.txt` / `.xpm` / `.xbm` | Text coders | Byte-identical |
| B08 | `magick INPUT -strip -define png:compression-level=0 -define png:filter=0 out.png` | PNG | Byte-identical |
| B09 | `magick INPUT -depth 8 out.bgr` / `.bgra` / `.graya` / `.rgbo` | Raw variants | Byte-identical |
| B10 | `magick INPUT -depth 8 out.gif` | Palette GIF | Byte-identical |
| B11 | `magick INPUT -depth 8 -compress none out.psd` | PSD (RGB/uncompressed) | Byte-identical |
| B12 | `magick solid.png -depth 8 out.yuv` | YUV 4:2:0 | Byte-identical |
| B13 | `identify -format '%f %m %wx%h\n'` | Text | Byte-identical |

The executable test is `scripts/byte_parity.sh` / `make byte-parity` and
currently covers 126 cases. JPEG, lossy WebP, and default-mode PNG remain
pixel-equivalence targets because their default encoders emit different
compression, timestamps, or metadata.

## Test layers

1. `blood test` — unit and in-memory pipeline tests.
2. Differential integration — run generated fixture commands through both binaries in the reference sandbox and evaluate the table above.
3. Clean build — `blood check`, `blood lint`, `blood build`, and `make install` smoke test.
4. Legacy scan — `scripts/scan_legacy_sources.py . --language c` (copy from port-project skill) finds no C implementation files.
