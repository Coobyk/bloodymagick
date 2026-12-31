# Non-functional requirements

## Correctness and determinism

- Same input and arguments produce identical bytes on every run.
- No timestamps or environment-derived metadata are embedded.
- All output images are validated to have `w * h * 4 == pixels.len()` before encoding.

## Safety

- Untrusted image files are parsed only through pure-Blood codecs with bounded dimensions and chunk counts.
- Integer dimensions are validated before multiplication/allocation; no unchecked overflow.
- SVG input is rasterized through the XML-bounded renderer; external references and DTD expansion are unsupported.
- No shell command execution is used for image processing, eliminating delegate injection.

## Performance

- Typical 1,000x1,000 image resize/composite runs in under 2 seconds on a modern x86-64 machine.
- Memory is proportional to input + result raster size (about 4 bytes per pixel each), plus small scratch buffers.
- Filters process rows streaming where practical and avoid per-pixel allocations.
- Decode cap defaults to 32M pixels; users can rely on explicit failure rather than OOM.

## Portability

- Pure-Blood application code compiles for Linux, macOS, and Windows targets supported by Blood.
- No native libraries are required beyond the Blood runtime and standard system libraries.
- File paths and output use `std.path`/std filesystem APIs, not Unix-only shell constructs.

## Usability

- Errors name the invalid file, option, or value and go to stderr.
- `-help` lists supported verbs and common examples.
- Exit status distinguishes usage errors from processing errors.
- `identify` output is script-friendly and stable.
