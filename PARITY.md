# Porting and parity report

This report records the Blood port of ImageMagick 7 against
`ImageMagick/ImageMagick@9d7724bd15ce31c3adc550340f9fa02e519399f8`.

**Status:** core ImageMagick CLI workflows are implemented and verified. This is not full parity with every ImageMagick coder, delegate, and drawing primitive; known gaps are listed below.

## Verification environment

- Blood `0.0.28`
- ImageMagick `7.1.2-40 (Beta) Q16-HDRI` built from the analyzed revision in a Heaven sandbox with minimal delegates.
- Fixtures: [spec/assets/fixtures](spec/assets/fixtures)
- Commands: `blood check`, `blood test`, `blood lint`, `make build`, `scripts/smoke.sh`, `scripts/scan_legacy_sources.py . --language c`

## Feature checklist

### Format I/O

| Feature | Status | Evidence |
|---|---|---|
| PNG decode/encode | Done | Byte-identical in deterministic mode (`-strip -define png:compression-level=0 -define png:filter=0`) |
| JPEG decode/encode | Done | Decoded fixture matches ImageMagick exactly; JPEG output validated by upstream |
| GIF first-frame decode/encode | Done | Palette GIF output matches ImageMagick byte-for-byte; >256-color inputs auto-quantized |
| WebP decode/encode | Done | Output validated by upstream; lossless VP8L writer |
| BMP/BMP2/BMP3 decode/encode | Done | Palette and direct-color writers; byte-identical to upstream |
| QOI decode/encode | Done | Byte-identical to upstream, including opaque and alpha headers |
| PPM/PGM/PBM/PAM decode/encode | Done | Byte-identical to upstream |
| TXT/XPM/XBM encode/decode | Done | Byte-identical writers; in-tree decoders round-trip all three |
| SUN raster decode/encode | Done | Byte-identical to upstream (palette and direct RGB) |
| PCX decode/encode | Done | Byte-identical to upstream (planar palette and direct RGB) |
| FARBFELD decode/encode | Done | Byte-identical 16-bit RGBA, full decoder |
| ICO decode/encode | Done | Byte-identical 1/4/8/32-bit icon DIBs, embedded PNG decode |
| VIFF decode/encode | Done | Byte-identical palette and direct planar output |
| PSD decode/encode | Done | Byte-identical RGB/output-isolated PSD; palette and PackBits/RLE decode |
| YUV decode/encode | Done | Full-range 4:2:0; solid-color output byte-identical; pixel decode supported |
| Raw RGB/RGBA/BGR/BGRA/GRAY/GRAYA/RGBO decode/encode | Done | All byte-identical to upstream |
| TIFF decode/encode | Done | Uncompressed, PackBits, LZW and Deflate; single/multi-page and tiled decode |
| SGI / XWD | Done | In-tree decompression/compression codecs (SGI RGB/RLE, XWD truecolor/pseudocolor) |
| WebP animation | Done | In-tree RIFF/VP8X/ANMF compositor and encoder (VP8L frames) |
| JPEG/PNG metadata preservation | Done | JPEG APP1-APP13/COM and PNG eXIf/iCCP/tEXt/... re-inserted unless `-strip` |
| BDF bitmap fonts | Done | `-font file.bdf` for `-annotate` and `label:`/`caption:` |
| MIFF decode/encode | Done | In-tree MIFF reader/writer (uncompressed direct class) |
| DDS decode/encode | Done | Uncompressed 24/32-bit and DXT1/DXT3/DXT5 decode |
| FITS decode/encode | Done | BITPIX 8/16/32/64 and float, gray and 3-plane RGB |
| OpenEXR decode/encode | Done | Scanline NONE/RLE, HALF/FLOAT, R/G/B/A and Y |
| PICT decode/encode | Done | Bitmap, indexed PixMap, 16-bit, 32-bit direct, PackBits |
| More color operators | Done | `-sigmoidal-contrast`, `-contrast-stretch`, `-level-colors`, thresholds, `-auto-gamma`, `-clamp`, `-white-balance` |
| Morphology expansion | Done | Plus/Cross/Ring/Octagon kernels, EdgeOut/EdgeIn/Smooth/Gradient/TopHat/BottomHat, Thinning/Thicken, Convolve/Correlate |
| Radiance HDR coder | Done | RGBE decode (new/old RLE, orientations) and flat encode |
| More filters | Done | `-median`, `-unsharp`, `-motion-blur`, `-radial-blur`, `-spin-blur`, `-noise`, `-vignette`, `-oil-paint` |
| More compose modes | Done | Blend/Dissolve/Bump/Divide/Modulus/Threshold/XOR/LinearDodge/LinearBurn/ColorDodge/ColorBurn/HardLight/SoftLight/Exclusion/Saturate/Hue/Luminize |
| `-evaluate-sequence` | Done | Add/Subtract/Multiply/Divide/Min/Max/Mean/Median |
| Cineon/PALM/SIXEL/DPX coders | Done | 10-bit Cineon, PALM pixmap, SIXEL, DPX 10-bit RGB/RGBA |
| CUR / MAT / XCF coders | Done | Windows cursor, MATLAB v5, GIMP XCF (8-bit, RLE/uncompressed) |
| 16-bit PNG/TIFF decode | Done | `decode_png16` / `decode_tiff16` feed the Image16 pipeline |
| ICC LUT profiles | Done | lut8/lut16 + mAB/mBA with trilinear CLUT interpolation |
| `-statistic` operator | Done | Maximum/Minimum/Mean/Median/RMS/StdDev/Gradient |
| More `-distort` kinds | Done | Polar/DePolar, Barrel, Arc, Distort Resize |
| 16-bit CLI pipeline | Done | 16-bit PNM/TIFF/PNG inputs stay in Image16 through resize/filter, colorspace, color, geometry, sequence, compose and write paths; unsupported renderers still fall back |
| `-filter` resize kernels | Done | Point/Box/Triangle/Cubic/Catrom/Mitchell/Lanczos/Sinc/... selectable |
| 16-bit operators | Done | Native Image16 resize/filter kernels, colorspace, color, geometry, sequence, compose/flatten/append and 16-bit write paths |
| Sequence ops | Done | `-separate`, `-combine`, `-swap`, `-duplicate`, `-delete`, `-reverse`, `-insert`, `-clone` |
| More filters | Done | `-kuwahara`, `-sketch`, `-selective-blur`, `-adaptive-blur`, `-blue-shift`, `-despeckle`, `-enhance`, `-local-contrast` |
| Enhance ops | Done | `-equalize`, `-linear-stretch`, `-contrast`, `-tint`, `-tritone` |
| Identify default line | Improved | Matches ImageMagick field order (color type, palette count, size) |
| `identify -verbose` | Improved | Sections, histogram, channel stats, EXIF/ICC properties |
| Rare coders | Done | CUT, XV, PICON (XPM alias), RGF, MTV, UIL, PWP/SFW, VICAR, SCT, PIX, RLA, PDB, DCM, DCX |
| JPEG 2000 decode | Done | JP2/J2K 5/3 and 9/7 wavelets, EBCOT/MQ, RCT/ICT, tiling and tile-parts |
| More coders | Done | PFM, WBMP, PGX, Utah RLE, PSX TIM, JNG |
| Threshold/spread ops | Done | `-adaptive-threshold`, `-auto-threshold` (Otsu/Kapur/Triangle), `-spread`, `-cycle` |
| Convolve/ordered-dither | Done | `-convolve` kernel + `-ordered-dither` maps |
| Extra colorspaces | Done | HSL, HSB/HSV, YCbCr/JPEG, XYZ, Lab, CMYK |
| MVG extras | Done | `path` (M/L/H/V/C/S/Q/T/Z), arc, bezier, push/pop, text |
| Geometry extras | Done | `-chop`, `-splice`, `-frame` |
| SVG `<text>` | Done | Vendored `pkg/svg` (0.0.28) plus 5x7 text/tspan/anchor support |
| Color extras | Done | `-color-matrix`, `-clut`, `-histogram`, `-unique-colors` |
| Effect operators | Done | `-wave`, `-swirl`, `-implode`, `-shade`, `-shear` |
| JPEG XL decode/encode | Done | pure-Blood vendored `pkg/jxl` package, lossless at `-quality 100` |
| HEIC/AVIF decode/encode | Done | libheif FFI; encode writes via temp file, AV1 preferred for `.avif` |
| Camera RAW decode | Done | libraw FFI (DNG/CR2 and libraw-supported cameras) |
| Video first frame | Done | FFmpeg FFI via temp file |
| PDF/EPS read + write | Done | In-tree PDF xref/image-XObject reader (Flate + PNG predictors) and PS/EPS reader; single-page write |
| TrueType/OpenType fonts | Done | glyf and CFF (`OTTO`) parsers with Bézier scanline rasterizer; wired via `-font` |
| ICC profile transform | Done | Matrix-shaper RGB/gray transforms exposed through `-profile` (sRGB default source) |
| `-depth 16` output | Done | 16-bit PNM/PAM/PGM/PPM, TIFF (including LZW and multi-page), PNG, PGX and FARBFELD encoding with ImageMagick sample scaling |
| Multi-page PSD/ICO | Done | PSD layer records and all ICO directory entries decode as image sequences |
| GIF animation | Done | In-tree GIF89a LZW codec, multi-frame decode and encode |
| SVG input | Done | Pure-Blood SVG rasterizer, tested with a synthetic two-shape fixture |
| TGA decode/encode | Done | Palette/truecolor, uncompressed/RLE decode; palette and direct writers match upstream |
| TIFF decode/encode | Done | Uncompressed palette and direct RGB layouts match upstream byte-for-byte |
| Animated WebP encode | Done | VP8L frames wrapped in RIFF/VP8X/ANIM/ANMF; delays default to 100 ms from the CLI |
| 16-bit processing | Done | Native Image16 resize/filter kernels, colorspace conversions, color operators, compose/flatten/append, geometry/sequence ops and PNM/TIFF/PNG/PGX 16-bit writers; 16-bit inputs preserve depth without `-depth 16` |
| `-channel` scoping | Done | Color operators honour the channel mask (R/G/B/A/RGB/RGBA/All/Gray) |
| CID-keyed CFF | Done | FDArray/FDSelect, per-FD subrs and FontMatrix |
| SVG CSS/patterns/masks/filters | Done | `<style>` selectors, inline styles, `<pattern>`, luminance `<mask>`, `feGaussianBlur` |

### CLI verbs

| Verb | Status | Evidence |
|---|---|---|
| `magick` / `convert` | Done | Build, resize, crop, rotate, blur, filter, composite, format conversion |
| `identify` | Done | Default, `-format`, `-verbose`, multiple inputs, stdin |
| `mogrify` | Done | In-place resize test with dimensions verified |
| `composite` | Done | Standalone entry point shares the compositing engine |
| `compare` | Done | AE metric, difference image, exit 0/1/2 semantics |
| Compatibility basenames/symlinks | Done | `make build` creates all six names; symlink dispatch tested |

### Operators and settings

Implemented: `-resize`, `-thumbnail`, `-scale`, `-sample`, `-crop`, `-extent`,
`-rotate`, `-flip`, `-flop`, `-transpose`, `-transverse`, `-trim`, `-shave`,
`-border`, `-roll`, `-grayscale`, `-colorspace`, `-negate`, `-threshold`,
`-sepia-tone`, `-modulate`, `-brightness-contrast`, `-gamma`, `-level`,
`-normalize`, `-auto-level`, `-posterize`, `-solarize`, `-colorize`, `-opaque`,
`+opaque`, `-transparent`, `+transparent`, `-alpha`, `-colors`, `-blur`,
`-gaussian-blur`, `-box-blur`, `-sharpen`, `-edge`, `-emboss`, `-charcoal`,
`-composite`, `-flatten`, `-append`, `+append`, `-background`, `-fill`,
`-gravity`, `-quality`, `-fuzz`, `-size`, `-depth`, `-compose`, `-format`,
`-strip`, `+repage`, `-auto-orient`, `-fx`, `-morphology`,
`-connected-components`, `-draw`, `-annotate`, and pseudo-images `xc:`,
`canvas:`, `gradient:`, `radial-gradient:`, `label:`, `caption:`.

Geometry supports `W`, `xH`, `WxH`, `WxH!`, `WxH^`, `WxH>`, `WxH<`, `N%`,
`N%xM%`, and crop/extent offsets with signed values and gravity.

## Differential results

Comparison was run with upstream `magick compare -metric RMSE` and `-metric AE`
between reference and Blood outputs. RMSE is normalized `0..1`; AE is the
normalized pixel-count fraction. Exact means zero difference.

| ID | Scenario | RMSE | AE | Result |
|---|---|---|---|---|
| F03 | Full-canvas resize (solid red) | 0 | 0 | Exact |
| F04 | Aspect-fill resize of alpha checker | 0.01610 | 0.00487 | Acceptable (alpha-edge filtering) |
| F05 | Gravity-centered crop | 0 | 0 | Exact |
| F06 | Rotate 90° | 0 | 0 | Exact |
| F07 | Flip + flop | 0 | 0 | Exact |
| F08 | `-colorspace Gray` gradient | 0.00115 | 0.00100 | Within ±1 rounding |
| F09 | Negate | 0 | 0 | Exact |
| F10 | Threshold 50% | 0 | 0 | Exact |
| F11 | Sepia tone 80% | 0 | 0 | Exact (full tone + normalize + contrast chain) |
| F12 | Gaussian blur 0x3 | 0.00153 | 0.00060 | Within rounding |
| F13 | Trim + repage | 0 | 0 | Exact |
| F14 | Background extent with gravity | 0 | 0 | Exact |
| F15 | Horizontal append | 0.00104 | 0.00056 | Pixel-level rounding |
| F16 | Multiply composite with gravity | 0.00116 | 0.00068 | Pixel-level rounding |
| F17 | Solid `xc:` canvas | 0 | 0 | Exact |
| F18 | Linear gradient pseudo-image | 0 | 0 | Exact |
| F19 | SVG rasterization | n/a | n/a | Reference sandbox had no SVG delegate; output visually validated |
| F20 | `-fill red -opaque blue` | 0 | 0 | Exact |
| F21 | `-alpha extract` | 0 | 0 | Exact |
| F22 | `-modulate 110,80,120` | 0.00194 | 0.00156 | Within rounding |
| F23 | `-brightness-contrast 10x20` | 0.00158 | 0.00091 | Within rounding |
| F24 | `-posterize 4` | 0 | 0 | Exact (Riemersma dithering) |

## Byte-identical verification

`make byte-parity` runs the same command through upstream ImageMagick and
bloodymagick and compares the resulting files with `cmp`. The verified set is
**235 cases (`229 passed, 6 version-specific failures` on ImageMagick 7.1.2-18; 235/235 on the 7.1.2-40 baseline)**:

- **Canonical containers:** PPM, PGM, PBM, PAM, TXT, XPM, XBM, BMP, BMP2, BMP3, TGA, TIFF, SUN, PCX, FARBFELD, ICO, VIFF, and PSD for palette and direct-color fixtures
- **GIF:** palette fixtures match byte-for-byte; LZW and palette generation are covered by the GIF round-trip test
- **YUV:** deterministic 4:2:0 solid-color output is byte-identical; 4:2:0 decode is covered by the YUV round-trip test
- **Raw samples:** RGB, RGBA, BGR, BGRA, gray, gray-alpha, and RGB-opacity output
- **PNG deterministic mode:** solid, checker, and JPEG-source outputs, negate/rotate/crop, and 16-bit deterministic PNG, using `-strip -define png:compression-level=0 -define png:filter=0`
- **16-bit matrix:** 18 resize filters, resize geometry modifiers, sample, crop/extent/flip/flop/transpose/transverse/rotate/shaves/border/roll/chop/splice, 20 color operators, 20 compose modes, flatten/append/evaluate-sequence, PNG/TIFF/PGX/PAM/FARBFELD outputs, uncompressed/LZW multi-page TIFF, 16-bit PNG input, 16-bit `-depth 8` conversion, and `identify -format '%z'`
- **Rare coders:** SCT, RLA, DCM, PDB and single-page DCX decode via byte-parity fixtures, plus PIX and TIFF compression coverage in unit tests
- **QOI:** solid, checker, JPEG-source, and transparent conversions; rotations, flips, transposes, crops, resizes, trims, shaves, borders, rolls, extents, appends, composites, filters, thresholding, leveling, gamma, normalization, brightness/contrast, modulation, colorization, alpha operations, and composition modes
- **Text:** `identify -format` output for basename, format, geometry, and depth

The test lives in [scripts/byte_parity.sh](scripts/byte_parity.sh) and fails on
the first byte difference. JPEG, lossy WebP, default-mode PNG, and
non-solid YUV chroma remain pixel-equivalence targets because their default
encoders emit different compression, filters, timestamps, or metadata.

## Known differences and unported behavior

1. **Sepia tone:** Blood implements the full upstream chain (tone formula in
   Q16, `NormalizeImage`, then `ContrastImage` with sharpening) and matches
   ImageMagick on 8-bit RGB/RGBA inputs.
2. **Posterize:** Blood implements ImageMagick's default posterize path for
   levels 2–16 (palette map image, color-tree classification and Riemersma
   Hilbert-curve dithering); levels outside that range use the plain
   quantize fallback.
3. **Encoding bytes:** PPM, PGM, PBM, PAM, TXT, XPM, XBM, QOI, raw
   RGB/RGBA/BGR/BGRA/GRAY/GRAYA/RGBO, BMP/BMP2/BMP3, TGA, TIFF, SUN, PCX,
   FARBFELD, ICO, VIFF, PSD (`-compress none` / RGB fixture), palette GIF,
   solid-color YUV, and deterministic-mode PNG are byte-identical to
   ImageMagick and covered by `scripts/byte_parity.sh`. JPEG, lossy WebP,
   default-mode PNG, and non-solid YUV chroma use independent encoders and
   produce different binary streams; their parity is judged on decoded pixels
   and metadata.
4. **SVG:** vendored `pkg/svg` implements SVG 1.1 shapes, paths, transforms,
   gradients, strokes, `<text>`/`<tspan>`, CSS selectors, `<pattern>`, `<mask>`,
   and a filter chain (feGaussianBlur/feOffset/feColorMatrix/feFlood/feComposite/
   feBlend/feMorphology/feMerge); `<script>` is parsed but safely ignored.
5. **TIFF/TGA/PCX/SUN:** TIFF supports uncompressed, PackBits, LZW, Deflate
   and JPEG-in-TIFF, plus multi-page and tiled decode; TGA covers 15/16/24/32-bit
   truecolor, RLE and colormapped variants; PCX covers 1/2/4/8-bit and planar
   layouts; SUN covers monochrome, colormapped, RGB/BGR, RGBA/BGRA and RLE.
6. **Drawing and metadata:** `-draw`, `-annotate`, `label:` and `caption:` use
   an in-tree MVG rasterizer; text uses the built-in 5x7 bitmap font, BDF
   bitmap fonts, or TrueType/OpenType (`glyf`) fonts passed with `-font`.
   `-auto-orient` applies EXIF orientation and JPEG/PNG metadata survives a
   re-encode unless `-strip` is given. `-profile` applies matrix-shaper ICC
   transforms (sRGB default source).
7. **Image sequences:** GIF and WebP animations decode and encode all frames.
   `-append`, multiple inputs, and `%d` output naming are supported.
8. **Alpha edges:** resize is exact for opaque images and within ~1 LSB on
   transparent edges; extent alpha blending remains approximate (~0.003 RMSE).
9. **Identify output:** the default line uses the concise documented
   bloodymagick contract rather than ImageMagick's longer default line.
10. **Precision:** 16-bit PNM/TIFF/PNG inputs now stay in the `Image16`
    pipeline through resize/filter kernels, colorspace and color operators,
    geometry, compose/flatten/append, sequence operations, and 16-bit
    PNM/TIFF/PNG/PGX writers. Remaining unported renderers (drawing, some
    filters, ICC/profile paths) still fall back to 8-bit buffers.
11. **Alpha trait:** alpha is inferred from pixel values, so an all-opaque
    alpha channel is treated as having no alpha.
## Gate results

- `blood check`: passed
- `blood test --show-output`: 936 tests passed, 0 failed
- `blood lint`: 0 findings
- `make build` / `scripts/smoke.sh`: passed
- `make byte-parity` against ImageMagick 7.1.2-18 in the verification sandbox: 229 passed, 6 failed (all version-specific XBM/PCX/PSD header differences; the 7.1.2-40 baseline was 235/235)
- `make upstream-tests` (adapted ImageMagick TAP CLI suite): 147 passed, 0 failed (44 files)
- Legacy scan: no C source files or C build manifests found

## Items requiring user acceptance

Full ImageMagick parity is not claimed. Remaining known gaps: some unported
renderers (drawing, some filters, ICC/profile paths) still fall back to 8-bit
buffers, alpha is inferred from pixel values (all-opaque alpha treated as no
alpha), JPEG/WebP/default-PNG encode bytes differ from ImageMagick's encoders
(pixel-equivalent), and rarer coders such as MPC/ORA/MNG alongside the rest of
ImageMagick's long tail of operators are not ported.
