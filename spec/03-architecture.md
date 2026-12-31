# Architecture

## Data model

`Image` holds:

- `w: u32`, `h: u32` — dimensions.
- `pixels: Vec<u8>` — tightly packed straight RGBA8, row-major, 4 bytes/pixel. RGB behind zero alpha is preserved.

An image list is `Vec<Image>`. Settings (`background`, `fill`, `gravity`, `quality`, `fuzz`, `size`, `depth`) persist across options in a command pipeline. Options are processed strictly left to right. Settings affect later operators; each operator consumes the current list and returns a new list.

## Modules

| Module | Responsibility |
|---|---|
| `app.io` | File reads/writes, extension and magic format detection, codec dispatch |
| `app.color` | Named/hex/rgb() color parser, channel helpers, blend math |
| `app.geometry` | Geometry parsing, aspect-fit sizing, gravity anchors |
| `app.ops` | Geometry, color, filter, and compositing pixel operators |
| `app.pseudo` | `xc:`, `canvas:`, `gradient:`, `radial-gradient:` generation |
| `app.render` | Encode image list to the target format |
| `app.inspect` | Header probing, identify templates, verbose output |
| `app.cli` | Argument parsing, entry-point dispatch, command execution |
| `app.main` | `main()` wiring and exit status |

## Dependencies

- `pkg/image` — decoding, encoding, resize/resample, crop, flatten, diff, probing.
- `pkg/svg` — SVG parsing, named colors, SVG rasterization.
- `std.sys` — filesystem, stdio, process arguments.

No C FFI or native image libraries are required. ImageMagick itself is only used during development for differential verification and is never linked.

## Data flow

1. Parse argv or compatibility verb.
2. For each token: if it begins with `-`, update settings or apply an operator; otherwise load an input (or write an output if outputs are already being emitted under `convert` semantics).
3. At the end of a `magick`/`convert` pipeline, write remaining images to the output path.
4. Encode via the selected format and report a concise error on failure.

## Design constraints

- All bounds checks are explicit; malformed dimensions must fail before allocating.
- Pixel loops avoid hidden copies and write into preallocated vectors.
- Output is deterministic: no timestamps, random IDs, or environment-dependent colors.
- `Image` algorithms use straight alpha mathematically; filters premultiply where needed and un-premultiply after.
