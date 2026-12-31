# bloodymagick specification

This specification defines **bloodymagick**, a Blood rewrite of the ImageMagick 7 command-line image processor.

- **Upstream:** ImageMagick, `https://github.com/ImageMagick/ImageMagick`
- **Analyzed revision:** `9d7724bd15ce31c3adc550340f9fa02e519399f8`
- **License classification:** Open source with compatible terms. ImageMagick's license permits derivative works and redistribution when the license and attribution are preserved. See [LICENSE](../LICENSE) and [NOTICE](../NOTICE).
- **Target language:** Blood `0.0.24`
- **Destination:** this repository
- **Platforms:** Linux x86-64 first; pure-Blood code is platform-neutral.
- **Default interface:** `magick` command-line executable with `convert`, `identify`, `mogrify`, `composite`, and `compare` compatibility modes.

## Documents

- [01-overview.md](01-overview.md) — problem, goals, scope
- [02-features.md](02-features.md) — feature matrix and priorities
- [03-architecture.md](03-architecture.md) — module boundaries and data flow
- [04-data-and-formats.md](04-data-and-formats.md) — image model, formats, colors
- [05-interfaces.md](05-interfaces.md) — CLI grammar, options, output, exit codes
- [06-user-flows.md](06-user-flows.md) — representative workflows
- [07-behavior-and-edge-cases.md](07-behavior-and-edge-cases.md) — ordering, validation, limits
- [08-nonfunctional.md](08-nonfunctional.md) — safety, performance, determinism
- [09-build-and-install.md](09-build-and-install.md) — toolchain and packaging
- [10-parity-test-plan.md](10-parity-test-plan.md) — differential acceptance tests
- [11-assets.md](11-assets.md) — fixture and media inventory

## Glossary

- **Image:** the in-memory raster model: width, height, and straight RGBA8 pixels.
- **Image list:** ordered images carried through the command pipeline.
- **Pseudo-image:** an image created from a pseudo-protocol such as `xc:red` or `gradient:white-black`.
- **Geometry:** ImageMagick size/offset syntax such as `100x50+10+20`, `50%`, `100x100!`, or `100x100^`.
- **Setting:** an option that mutates parser/operation state but not pixels directly (`-background`, `-gravity`, `-quality`).
- **Operator:** an option that transforms the current image(s) (`-resize`, `-crop`, `-negate`).
- **Differential test:** execution of the same fixture and command through upstream `magick` and bloodymagick, followed by pixel and metadata comparison.

## Open questions

- Full parity with ImageMagick's hundreds of coders, delegates, drawing primitives, and color-management stack is outside this first release. Unsupported coders must fail loudly with `Unsupported format` rather than silently degrade.
- Exact text rendering requires font files and shaping; raster text is therefore an explicit non-goal in this release.
