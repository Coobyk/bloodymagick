# User flows

Because the product is a CLI, outputs are raster fixtures and terminal transcripts rather than GUI screenshots.

## Flow 1 — Convert and resize

```sh
magick input.png -resize 200x100 output.jpg
```

1. Read `input.png`, validate header, decode to straight RGBA8.
2. Fit to 200x100 preserving aspect ratio.
3. Encode JPEG with quality 92 (or `-quality` value).
4. Write `output.jpg`; exit 0.

Observable result: output dimensions fit the box and pixels match ImageMagick's semantics (filter differences accepted within the parity tolerance stated in `10-parity-test-plan.md`).

## Flow 2 — Pipeline of geometry and color

```sh
magick input.png -crop 64x64+8+8 +repage -rotate 90 \
  -grayscale Rec709Luma -negate output.png
```

Expected: crop first, remove virtual canvas, rotate clockwise, convert to luma, invert RGB channels, preserve alpha.

## Flow 3 — Create and annotate image from canvas

```sh
magick -size 320x180 gradient:'#1e3a8a'-'#f97316' \
  -gravity Center -fill white -colorize 20% canvas.png
```

Expected: deterministic 320x180 vertical gradient, then blended 20% with white.

## Flow 4 — Composite

```sh
magick -size 100x100 xc:white overlay.png -gravity SouthEast -compose Multiply -composite result.png
```

Expected: overlay placed at bottom-right with clipping, multiply mode applied, opaque result.

## Flow 5 — Identify metadata

```sh
identify -format '%f %m %wx%h\n' image.png
```

Expected: basename, format, and dimensions. Missing files produce stderr error and exit 1.

## Flow 6 — In-place batch transform

```sh
mogrify -resize 50% -quality 85 images/*.jpg
```

Expected: each file overwritten with its resized result; no extra files created.

## Flow 7 — Compare

```sh
compare -metric AE a.png b.png diff.png
```

Expected: prints mismatch count to stderr (ImageMagick emits metric text on stderr), optionally writes a difference image, returns 1 when different.
