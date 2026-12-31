# Data and formats

## Raster model

- Dimensions are positive `u32` values. Zero width or height is invalid.
- Pixel order is top-to-bottom, left-to-right.
- Pixel encoding is RGBA8: `r, g, b, a`, all straight (not premultiplied).
- Default background is `#ffffff`; default fill is `#000000`.
- Composite and resize calculations clamp each channel to `0..=255` and round half away from zero unless a delegated codec defines its own rule.

## Supported formats

| Extension | Magic | Reader | Writer | Default quality |
|---|---|---|---|---|
| `.png` | `89 50 4E 47` | `image.decode` | `image.png_encode`; deterministic stored-DEFLATE writer | lossless |
| `.jpg`, `.jpeg` | `FF D8` | `image.decode` | `image.jpeg_encode_420` | 92 |
| `.gif` | `GIF87a`/`GIF89a` | `image.decode` (first frame) | `image.gif_encode` | — |
| `.webp` | `RIFF....WEBP` | `image.decode` | `image.webp_encode` | lossless |
| `.bmp` | `BM` | `image.decode` | `encode_bmp_v5` | — |
| `.tif`, `.tiff` | `II*\0` / `MM\0*` | `decode_tiff` | `encode_tiff` | none |
| `.tga` | palette or truecolor header | `decode_tga` | `encode_tga` | none |
| `.qoi` | `qoif` | `image.decode` | `image.qoi_encode` | lossless |
| `.ppm` | `P3`/`P6` | `image.decode` | `image.ppm_encode` | none |
| `.svg` | `<svg`/XML prolog | `svg.render` | — | — |
| `.bmp2` / `bmp2:` | `BM` | `image.decode` | `encode_bmp_v2` | deterministic |
| `.bmp3` / `bmp3:` | `BM` | `image.decode` | `encode_bmp_v3` | deterministic |
| `.pgm` | `P5` | `decode_pnm` | `encode_pgm` | deterministic |
| `.pbm` | `P4` | `decode_pnm` | `encode_pbm` | deterministic |
| `.pam` | `P7` | `decode_pnm` | `encode_pam` | deterministic |
| `.txt` | pixel enumeration | `decode_txt` | `encode_txt` | deterministic |
| `.xpm` | `/* XPM */` | `decode_xpm` | `encode_xpm` | deterministic |
| `.xbm` | `#define` | `decode_xbm` | `encode_xbm` | deterministic |
| `.sun` / `.ras` | `59 A6 6A 95` | `decode_sun` | `encode_sun` | deterministic |
| `.pcx` | `0A 05 01` | `decode_pcx` | `encode_pcx` | deterministic |
| `.ff` / `farbfeld` | `farbfeld` | `decode_farbfeld` | `encode_farbfeld` | deterministic |
| `.ico` | `00 00 01 00` | `decode_ico` | `encode_ico` | deterministic |
| `.viff` / `.vff` | `AB 01 01 03 02` | `decode_viff` | `encode_viff` | deterministic |
| `.psd` | `8BPS` | `decode_psd` | `encode_psd` | deterministic uncompressed RGB |
| `.gif` | `GIF89a` | `image.decode` | `image.gif_encode` + ImageMagick-compatible framing | palette-exact |
| `.yuv` | raw 4:2:0 | `decode_yuv` with `-size` | `encode_yuv` | deterministic solid-color |
| `.rgb` / `rgb:` | raw | `decode_raw` with `-size` | raw RGB8 | deterministic |
| `.rgba` / `rgba:` | raw | `decode_raw` with `-size` | raw RGBA8 | deterministic |
| `.bgr` / `.bgra` / `.graya` / `.rgbo` | raw | `decode_raw` with `-size` | raw channel layouts | deterministic |
| `.gray` / `gray:` | raw | `decode_raw` with `-size` | raw Rec709-luma gray8 | deterministic |

Format selection order for output: explicit `FORMAT:path` prefix, then filename extension. Unknown or mismatched formats are errors.

Deterministic PNG byte parity uses `-strip -define png:compression-level=0 -define png:filter=0`; this selects an uncompressed stored-DEFLATE renderer with libpng-compatible adaptive row filters.

## Color grammar

Accepted forms:

- `#RGB`, `#RGBA`, `#RRGGBB`, `#RRGGBBAA`
- `rgb(r,g,b)`, `rgba(r,g,b,a)` with decimal or percentage channels
- `gray(N)` / `gray(N%)`
- `transparent`, `none`
- CSS/SVG named colors (`red`, `rebeccapurple`, `cornflowerblue`, etc.) from `pkg/svg`'s 148-color table
- ImageMagick pseudocolor aliases handled by the same table (`grey` → `gray`)

Case is ignored. An unknown color is a user error naming the token.

## Geometry grammar

| Form | Meaning |
|---|---|
| `W` | Width, proportional height |
| `xH` | Height, proportional width |
| `WxH` | Fit within box, preserving aspect |
| `WxH!` | Exact size, ignore aspect |
| `WxH^` | Fill box, preserving aspect (may exceed one dimension) |
| `WxH>` / `WxH<` | Shrink-only / enlarge-only |
| `N%` / `NxM%` | Percentage of source dimensions |
| `WxH+X+Y` | Size plus positive offset |
| `WxH-X-Y` | Size plus negative offset |

Zero dimensions are invalid except that operators may treat a missing dimension as source-derived.

## Limits

- Default decode cap: 32,000,000 pixels.
- Hard raster cap: 67,108,864 pixels (256 MiB RGBA8).
- Maximum dimension: 65,535 for output operations with bounded scratch buffers; larger decoded images fail.
- Unknown options fail rather than being ignored.
