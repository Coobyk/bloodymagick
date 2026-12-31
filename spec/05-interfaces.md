# Interfaces

## Executables and dispatch

One compiled executable supports compatibility modes determined by its basename or an optional verb:

| Invocation | Behavior |
|---|---|
| `magick [options] input [options] output` | Convert pipeline |
| `magick identify [options] file...` | Inspect images |
| `magick mogrify [options] file...` | Transform each file in place |
| `magick composite [options] overlay base output` | Composite |
| `magick compare [options] a b [diff]` | Compare |
| `convert ...` | Same as `magick` |
| `identify ...` | Same as `magick identify` |
| `mogrify ...` | Same as `magick mogrify` |
| `composite ...` | Same as `magick composite` |
| `compare ...` | Same as `magick compare` |

If the first argument is a known verb (`identify`, `mogrify`, `composite`, `compare`), dispatch to that mode even when the executable is named `magick`.

## Conversion grammar

```text
magick [input-settings] INPUT [operator [args]...] [output-settings] OUTPUT...
```

- Inputs include files and pseudo-images (`xc:red`, `gradient:white-black`).
- Inputs are loaded into an image list before subsequent operators.
- `-` reads stdin when used as an input and writes stdout when used as an output; a format prefix selects the codec.
- Options are processed in order. Operators apply to every image in the current list unless stated otherwise.
- For compatibility, in `convert` mode a leading input may be followed by output at the end (the `magick` command also accepts this form used by scripts).
- On `magick` with `-size` and a pseudo-image, a single input image is generated.

## Options

### General

- `-version`, `--version`, `-v` — print `bloodymagick` and supported format list.
- `-help`, `--help`, `-h` — print concise usage.
- `-quiet` — suppress non-error diagnostics.
- `-respect-parentheses` accepted as a no-op.

### Settings

- `-background COLOR`
- `-fill COLOR`
- `-gravity NAME` (`Center`, `NorthWest`, `North`, `NorthEast`, `West`, `East`, `SouthWest`, `South`, `SouthEast`)
- `-quality N` (1–100; 0 means codec default)
- `-fuzz N%` (0–100; bare integer treated as 0–65535 quantum scaled to percent)
- `-size WxH`
- `-depth N`
- `-define KEY=VALUE` (stored; recognized keys accepted)
- `-format TEMPLATE` (identify/compare output)
- `-colorspace NAME`
- `-compose MODE`
- `-channel NAME` accepted (`RGB`, `RGBA`, `All`).

### Operators

`-resize`, `-thumbnail`, `-scale`, `-sample`, `-crop`, `-extent`, `-rotate`, `-flip`, `-flop`, `-transpose`, `-transverse`, `-trim`, `-shave`, `-border`, `-roll`, `-grayscale`, `-negate`, `-threshold`, `-sepia-tone`, `-modulate`, `-brightness-contrast`, `-gamma`, `-level`, `-normalize`, `-posterize`, `-solarize`, `-colorize`, `-opaque`, `-transparent`, `-alpha`, `-colors`, `-blur`, `-gaussian-blur`, `-box-blur`, `-sharpen`, `-edge`, `-emboss`, `-charcoal`, `-composite`, `-flatten`, `-append`, `+append`, `+repage`, `+opaque`, `+transparent`, `-ping`, `-verbose`, `-strip`.

`-colorspace` is both a setting and an operator: it converts the current image(s) and records the colorspace state.

## Identify output

Default line:

```text
NAME FORMAT WIDTHxHEIGHT DEPTH-bit COLORSPACE ALPHA
```

Example: `icon.png PNG 64x64 8-bit sRGB TrueAlpha`.

`-format` supports:

| Escape | Value |
|---|---|
| `%f` | basename |
| `%d` | directory |
| `%m` | uppercase format (`PNG`, `JPEG`) |
| `%w`, `%h` | width, height |
| `%z` | depth (8) |
| `%b` | byte size |
| `%n` | image index |
| `%q` | quality |
| `%[width]`, `%[height]`, `%[format]`, `%[colorspace]`, `%[channels]` | named properties |

Literal `%%` prints `%`; unknown escapes print literally.

## Composite and compare entry points

```text
composite [-gravity G] [-compose M] overlay base output
compare [-metric AE] [-fuzz N%] a b [diff-output]
```

`compare` prints the absolute error count and exits `0` when equal, `1` when different, and `2` on error.

## Errors and exit codes

- `0` success.
- `1` operational error: missing file, malformed image, invalid geometry/color, unsupported format, or pipeline failure.
- `2` usage error: missing output, unknown option, bad option argument.
- Diagnostics go to stderr prefixed `bloodymagick:`.
- Malformed/unsupported messages include the input path and a concise reason.
