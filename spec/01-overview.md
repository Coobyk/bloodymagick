# Overview

ImageMagick is the standard command-line toolkit for transforming raster images. Users compose a pipeline from an input image, settings, and image operators, then write one or more output files.

bloodymagick preserves that command model in Blood while relying on pure-Blood image codecs and algorithms. It targets scripts and build pipelines that need deterministic, dependency-free conversion and raster processing.

## Goals

1. Read and write the common web and distribution formats: PNG, JPEG, GIF, WebP, BMP, TIFF, TGA, QOI, PPM/PGM/PBM, and SVG input.
2. Preserve ImageMagick's left-to-right option pipeline and most-used operators for geometry, color, filters, composition, and metadata inspection.
3. Support the compatibility entry points `magick`, `convert`, `identify`, `mogrify`, `composite`, and `compare`.
4. Produce clear diagnostics and nonzero exits for malformed inputs, unsupported formats, and invalid options.
5. Remain a pure-Blood implementation with no runtime dependency on ImageMagick or native image libraries.

## Target users

- Developers replacing ImageMagick calls in image-processing scripts.
- CI pipelines that generate thumbnails, sprites, and deterministic test images.
- Blood projects needing an embeddable raster-processing library.

## Main capabilities

- Format conversion and probing.
- Resize, crop, extent, rotate, flip, trim, border, and canvas composition.
- Grayscale, threshold, negate, sepia, modulate, brightness/contrast, levels, gamma, normalize, posterize, solarize, color replacement, and alpha handling.
- Gaussian blur, sharpen, edge detection, emboss, and box blur.
- Image stacking, alpha flattening, and compositing modes.
- Canvas generation (`xc:`, `canvas:`, `gradient:`, `radial-gradient:`).
- Metadata output with ImageMagick-style `-format` escapes.

## Non-goals

- Vector drawing primitives beyond SVG input, custom fonts, or text rasterization.
- ImageMagick delegates, plugins, OpenCL/GPU acceleration, and coders not listed in `02-features.md`.
- Exact binary-byte identity with ImageMagick encoders; parity is evaluated on decoded pixels and observable metadata unless stated otherwise.
- ICC profile transforms, EXIF orientation rewriting, and HDR/float image pipelines.
