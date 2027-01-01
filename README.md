<img src="assets/icon.svg" width="64" height="64" alt="">

# bloodymagick

A pure-Blood rewrite of the ImageMagick 7 command-line image processor.

`bloodymagick` provides ImageMagick-compatible conversion, geometry, color, filter, compositing, and inspection workflows without linking against ImageMagick. It supports PNG, JPEG, GIF (including animation), WebP (including animated decode/encode), BMP/BMP2/BMP3, TIFF (8/16-bit, uncompressed/LZW/PackBits/Deflate/JPEG, multi-page, tiled), TGA (15/16/24/32-bit), SUN, PCX (1/2/4/8-bit, DCX multi-page), QOI, PPM/PGM/PBM/PAM (8/16-bit), FARBFELD, ICO (multi-frame), VIFF, PSD (layers/multi-page), MIFF, SGI, XWD, DDS, FITS, EXR, PICT, HDR, CIN, PALM, SIXEL, DPX, SVG (shapes, paths, gradients, text, CSS, patterns, masks, blur), PDF/EPS read and write, TXT/XPM/XBM, DCM, PDB, PIX, RLA, SCT, JPEG XL (pure-Blood `pkg/jxl`), HEIC/AVIF (libheif, decode + encode), camera RAW (libraw), video first frame (FFmpeg), and raw RGB/RGBA/BGR/BGRA/GRAY/GRAYA/RGBO/YUV output. 16-bit PNM/TIFF/PNG inputs run through the native `Image16` resize, colorspace, color, compose and geometry pipeline and keep 16-bit depth on output unless `-depth 8` is requested. Operators include `-fx`, `-morphology`, `-connected-components`, `-distort`, `-evaluate`, `-function`, `-draw`, `-annotate`, `-auto-orient`, `-profile` (ICC), `-depth 16`, `-font` (BDF, TrueType and CFF OpenType), `-color-matrix`, `-clut`, `-histogram`, `-unique-colors`, `-wave`, `-swirl`, `-implode`, `-shade`, `-shear`, `-channel`, `-sigmoidal-contrast`, `-contrast-stretch`, `-level-colors`, `-black-threshold`, `-white-threshold`, `-auto-gamma`, `-clamp`, `-white-balance`, `-median`, `-unsharp`, `-motion-blur`, `-radial-blur`, `-spin-blur`, `-noise`, `-vignette`, `-oil-paint`, `-evaluate-sequence`, `-separate`, `-combine`, `-equalize`, `-linear-stretch`, `-contrast`, `-tint`, `-tritone`, `-kuwahara`, `-sketch`, `-despeckle`, `-enhance`, and `label:`/`caption:` pseudo-images.

The HEIC/AVIF, camera RAW, and video codecs are native FFI wrappers. Release binaries statically link libheif (with libde265, x265 and libaom), libraw and the FFmpeg libraries, so a downloaded release has no extra runtime dependencies. Source builds use the system development packages `libheif-dev`, `libraw-dev`, and the FFmpeg development libraries (`libavformat-dev`, `libavcodec-dev`, `libavutil-dev`, `libswscale-dev`). JPEG XL is pure Blood (vendored `pkg/jxl`).

This project is a derivative work that preserves the ImageMagick License and attribution; see [LICENSE](LICENSE) and [NOTICE](NOTICE). The analyzed upstream revision and full behavioral contract are recorded in [spec/README.md](spec/README.md).

## Build

Requires Blood `0.0.28` or newer and Clang 16+.

```sh
blood pkg lock
blood check
blood test
make build
```

`make build` creates `bin/bloodymagick`. `make install` installs it and creates compatibility aliases for `magick`, `convert`, `identify`, `mogrify`, `composite`, and `compare`. Install with:

```sh
make install PREFIX="$HOME/.local"
```

## Examples

```sh
# Convert and resize
magick photo.png -resize 800x800 -quality 85 photo.jpg

# Crop, rotate, and grayscale
magick input.png -crop 200x200+20+20 +repage -rotate 90 -colorspace Gray output.png

# Generate a canvas
magick -size 320x180 gradient:'#1e3a8a'-'#f97316' canvas.png

# Composite
magick base.png overlay.png -gravity SouthEast -compose Multiply -composite result.png

# Inspect
identify -format '%f %m %wx%h\n' image.png

# In-place resize
mogrify -resize 50% *.jpg

# Compare
compare -metric AE a.png b.png diff.png
```

Run `magick -help` for the full option list implemented by the CLI.

## Verification

- `blood check` — compile-time verification
- `blood test` — unit and format round-trip tests
- `blood lint` — style checks
- `make byte-parity` — runs 235 byte-for-byte checks against an installed ImageMagick `magick` command across canonical coders (`PPM`, `PGM`, `PBM`, `PAM`, `TXT`, `XPM`, `XBM`, `QOI`, `BMP*`, `TGA`, `TIFF`, `SUN`, `PCX`, `FARBFELD`, `ICO`, `VIFF`, `PSD`, palette `GIF`, deterministic PNG/YUV, raw variants, a broad 16-bit operator/compose/TIFF/PNG matrix, rare-coder decodes, and deterministic operators); set `IMAGEMAGICK_BIN` if it is not on `PATH`
- `make upstream-tests` — runs 147 adapted ImageMagick TAP CLI checks (see [tests/README.md](tests/README.md))
- `scripts/scan_legacy_sources.py . --language c` — confirms no legacy C sources remain
- [PARITY.md](PARITY.md) — feature-by-feature parity results and known differences
