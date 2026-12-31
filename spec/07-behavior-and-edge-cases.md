# Behavior and edge cases

## Pipeline ordering

- Options are applied in argument order.
- Settings are retained for later operators.
- Multiple input images form a list. Unary operators transform every list item in order.
- `-append` and `+append` collapse the list to one image.
- `-composite` requires at least two images; the last image is the overlay and the previous image is the base.

## Geometry semantics

- `-resize WxH` never enlarges by accident when only one dimension is supplied; missing axis follows aspect ratio.
- `-resize 100x100>` shrinks only if width or height exceeds 100, otherwise leaves dimensions unchanged.
- `-resize 100x100<` enlarges only when below the target, otherwise unchanged.
- `-resize 100x100^` fills the box preserving aspect; the larger derived dimension may exceed the box.
- `-resize 50%` rounds both dimensions to nearest integer with a minimum of 1.
- `-crop WxH+X+Y` clips to image bounds; negative offsets are relative to the opposite edge. A crop outside all bounds fails.
- `+repage` is accepted after `-crop` and is observable as a no-op because the raster model has no virtual canvas.

## Color semantics

- `-threshold` uses Rec.601 luma for color pixels and compares against `value * 2.55` when given a percentage; output is black/white with alpha preserved.
- `-fuzz` modifies `-opaque`, `+opaque`, `-transparent`, `+transparent`, and `-trim`.
- `-opaque` changes only exactly matching pixels within fuzz; `+opaque` changes all pixels outside that range.
- `-transparent` sets alpha to 0, retaining hidden RGB.
- `-alpha off` sets alpha to 255; `-alpha extract` converts alpha into a grayscale RGB image.

## Alpha and filters

- Resize and filters operate on premultiplied color so transparent pixels do not bleed color.
- Alpha is clamped to `0..=255` after compositing.
- Compositing uses straight-alpha Porter-Duff over for `.Over`; other modes blend RGB channels then preserve the base alpha for opaque inputs.

## Parsing

- Negative numbers after `-crop`, `-roll`, or `-rotate` are option arguments, not options.
- `--` ends option parsing; remaining tokens are input/output paths.
- Unknown operators fail with exit 2 and list the offending token.
- Option missing its argument fails with exit 2.

## Limits and failures

- Decode errors from the image package map to `bloodymagick: <path>: malformed image` or `unsupported image format`.
- Pixel-limit failures mention requested dimensions.
- JPEG quality outside 1..=100 is clamped; zero selects the default (92).
- GIF output with more than 256 exact colors fails with an actionable error.
- Output write failure is reported and exits 1.

## Quirks retained for compatibility

- `convert` is an alias; `magick` with no output prints an error rather than silently succeeding.
- `-version` succeeds without inputs.
- Filename format prefix (`png:-`) overrides extension.
- Uppercase and mixed-case format names are accepted.
