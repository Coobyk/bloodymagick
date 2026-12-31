# Feature matrix

Priority: **P0** required for release, **P1** important, **P2** deferred.

## Input and output formats

| Feature | Input | Output | Priority | Notes |
|---|---|---|---|---|
| PNG | Gray, GA, RGB, RGBA, indexed, 1/2/4/8/16-bit | RGB8 or RGBA8 | P0 | Alpha preserved when present |
| JPEG | 8-bit baseline/progressive | Baseline 4:4:4 or 4:2:0 | P0 | `-quality` 1–100 |
| GIF | First frame and composited animation reader | First frame / exact <=256 colors | P0 | Unrepresentable output fails |
| WebP | VP8, VP8L, ALPH | Lossless VP8L | P0 | |
| BMP | Indexed, RLE, RGB, bitfields, V4 | 32-bit BGRA | P0 | |
| TIFF | 8/16-bit gray/RGB/RGBA, palette, strips | 8-bit RGBA | P0 | First IFD |
| TGA | TGA 1.0 and 2.0 | TGA 2.0 | P0 | |
| QOI | RGB/RGBA | RGBA | P0 | |
| PNM | P3/P6 PPM | P6 PPM | P0 | PGM/PBM accepted through conversion |
| SVG | SVG 1.1 raster subset | — | P1 | Rasterized with `svg.render` |
| `xc:` / `canvas:` | Color name or tuple | — | P0 | Requires `-size` |
| `gradient:` / `radial-gradient:` | Color or color-color | — | P1 | Vertical linear or radial ramp |
| ImageMagick drawing/MVG, PDF, PS, video | — | — | P2 | Explicitly unsupported |

## Settings

| Option | Behavior | Priority |
|---|---|---|
| `-background COLOR` | Fill used by rotation, extent, flatten | P0 |
| `-gravity Center\|NorthWest\|...` | Anchor for crop/extent/composite | P0 |
| `-quality N` | JPEG/GIF/WebP encoder quality | P0 |
| `-fuzz N%` | Tolerance for color replacement and trim | P0 |
| `-fill COLOR` | Color for border/background-style operators | P1 |
| `-size WxH` | Canvas size for pseudo-images | P0 |
| `-depth N` | Validated output depth setting (8/16 accepted) | P1 |
| `-format STRING` | Identify output template | P0 |
| `-colorspace NAME` | `Gray`/`GRAY`, `sRGB`, `RGB` conversion | P0 |
| `-define`, `-compress`, `-strip` | Accepted and recorded; no metadata emitter | P1 |

## Geometry operators

| Option | Behavior | Priority |
|---|---|---|
| `-resize GEOMETRY` | Aspect-preserving Lanczos resize; `!`, `^`, `<`, `>`, `%` | P0 |
| `-thumbnail GEOMETRY` | Same as resize; strips metadata | P0 |
| `-scale GEOMETRY` | Aspect-preserving fast scale | P1 |
| `-sample GEOMETRY` | Nearest-neighbor resize | P1 |
| `-crop GEOMETRY` | Crop with gravity; optional `+repage` | P0 |
| `-extent GEOMETRY` | Place image on a larger/smaller canvas | P0 |
| `-rotate DEGREES` | 90/180/270 exact; arbitrary via inverse bilinear map | P0 |
| `-flip` / `-flop` | Vertical / horizontal reflection | P0 |
| `-transpose` / `-transverse` | Diagonal reflections | P1 |
| `-trim` | Remove border matching corner color within fuzz | P1 |
| `-shave GEOMETRY` | Remove equal border pixels | P1 |
| `-border GEOMETRY` | Add border using background/fill | P1 |
| `-roll GEOMETRY` | Cyclic x/y offset | P1 |
| `-gravity` | Applied to crop, extent, border, composite | P0 |

Geometry grammar: `WxH`, `W`, `xH`, `WxH+X+Y`, `WxH-X-Y`, `N%`, `NxM%`; modifiers `!` ignore aspect, `^` fill, `>` only if larger, `<` only if smaller.

## Color operators

| Option | Behavior | Priority |
|---|---|---|
| `-colorspace Gray` | Rec. 601 luma to gray RGBA | P0 |
| `-grayscale METHOD` | `Rec601Luma`, `Rec709Luma`, `Average` | P0 |
| `-negate` | Invert RGB, preserve alpha | P0 |
| `-threshold VALUE` | 0–100% or 0–255 luma threshold | P0 |
| `-sepia-tone VALUE` | Sepia transform | P0 |
| `-modulate B,S,H` | Percentage brightness, saturation, hue | P1 |
| `-brightness-contrast BxC` | Percentage brightness and contrast | P1 |
| `-gamma VALUE` | Per-channel power law | P1 |
| `-level BLACK,WHITE` | Linear input level normalization | P1 |
| `-normalize` | Stretch min/max luma to full range | P1 |
| `-posterize LEVELS` | Quantize channels to N levels | P1 |
| `-solarize VALUE` | Invert values above threshold | P1 |
| `-colorize VALUE` | Blend image with fill color | P1 |
| `-opaque COLOR` / `+opaque` | Replace matching / nonmatching pixels within fuzz | P0 |
| `-transparent COLOR` / `+transparent` | Set alpha 0 for matching / nonmatching pixels | P0 |
| `-alpha MODE` | `on`, `off`, `set`, `opaque`, `extract` | P1 |
| `-colors N` | Uniform 5-bit histogram palette quantization | P2 |

## Filters

| Option | Behavior | Priority |
|---|---|---|
| `-blur RADIUSxSIGMA` | Separable Gaussian convolution, premultiplied alpha | P0 |
| `-gaussian-blur RADIUSxSIGMA` | Alias of `-blur` | P0 |
| `-box-blur RADIUS` | Separable box average | P1 |
| `-sharpen RADIUSxSIGMA` | Unsharp mask | P1 |
| `-edge RADIUS` | Sobel gradient magnitude | P1 |
| `-emboss RADIUS` | Directional relief filter | P1 |
| `-charcoal RADIUSxSIGMA` | Blur + edge emphasis | P2 |

## Composition and sequence

| Option | Behavior | Priority |
|---|---|---|
| `-composite` | Composite next image over current with `-compose` | P0 |
| `-compose MODE` | `Over`, `Copy`, `Multiply`, `Screen`, `Overlay`, `Darken`, `Lighten`, `Difference`, `Add` | P0 |
| `-gravity` | Placement anchor for composite | P0 |
| `-flatten` | Composite image list onto background | P0 |
| `-append` / `+append` | Vertical / horizontal image stacking | P0 |
| `-background` | Flatten/stack canvas color | P0 |

## Inspection and file actions

| Option/verb | Behavior | Priority |
|---|---|---|
| `identify FILE...` | Print `name FORMAT WxH ...` lines | P0 |
| `magick identify ...` | Same | P0 |
| `-format TEMPLATE` | `%f %m %w %h %z %b %n %q %[width] %[height] %[format] %[colorspace]` | P0 |
| `-verbose` | Multi-line image properties | P1 |
| `-ping` | Header-only inspect | P1 |
| `mogrify FILE... -op ...` | Transform files in place | P1 |
| `composite OVERLAY BASE OUT` | Standalone compositing entry point | P1 |
| `compare A B [DIFF]` | AE metric output and exit code 0/1 | P1 |
| Multiple outputs | One output per image; `%d` sequence substitution | P1 |
