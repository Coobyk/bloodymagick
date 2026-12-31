# Build and install

## Prerequisites

- Blood `0.0.24` (or newer compatible)
- Clang 16+ for native builds
- `pkg/image` and `pkg/svg` official Blood packages, locked in `package.lock`

## Build

```sh
blood check
blood test
blood build app.main --release -o bin/bloodymagick
```

The repository `Makefile` wraps these commands:

```sh
make check
make test
make build      # builds bin/bloodymagick
make install PREFIX=$HOME/.local
```

`make install` places `bloodymagick`, `magick`, `convert`, `identify`, `mogrify`, `composite`, and `compare` in `$PREFIX/bin`. Compatibility symlinks are created only by `make install`; Blood rejects symlinks inside the package tree on subsequent builds.

## Dependency setup

Official packages resolve at the compiler's matching release tag:

```blood
Package {
    name: "bloodymagick"
    entry: "app.main"
    deps: [
        Dep { name: "image", source: .Blood }
        Dep { name: "svg", source: .Blood }
    ]
}
```

Run `blood pkg lock` after dependency changes.

## Platform support

- Primary verified target: Linux x86-64.
- Pure-Blood image and SVG dependencies have no platform-specific build steps.
- Compatibility symlinks are Unix-oriented; Windows users invoke `bloodymagick.exe <verb>`.

## Upstream build for verification only

ImageMagick 7 is built from the analyzed revision in a Heaven sandbox with minimal delegates for differential tests. It is not part of the installed bloodymagick artifact.
