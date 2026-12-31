# CLI test port

`tests/cli/` contains an adaptation of ImageMagick's upstream TAP CLI test
suite (`tests/cli/**/*.tap`) for the subset of the CLI that bloodymagick
implements. Run the whole port with:

```sh
make upstream-tests
# or
scripts/run_upstream_tests.sh
```

The runner executes every `tests/cli/**/*.tap` file with `bash` and reports the
TAP output. Shared helpers live in `tests/common.sh` (`tap_plan`, `tap_ok`,
`tap_fail`, `tap_eq`, `tap_run`, `tap_finish`, plus an `identify` wrapper);
`tests/input/rose.pnm` is copied from ImageMagick's upstream test fixtures and
is covered by the repository's `LICENSE` and `NOTICE`.

## Adapted tests

| Ported file | Upstream source | Checks |
| --- | --- | --- |
| `cli/coders/pnm.tap` | `coders/pnm.tap` | PNM/PGM/PAM decode, file, and stdin paths |
| `cli/coders/gif.tap` | `coders/gif.tap` | single-frame palette GIF round trips |
| `cli/coders/icon.tap` | `coders/icon.tap` | ICO output dimensions and round trips |
| `cli/coders/viff.tap` | `coders/viff.tap` | palette and direct-color VIFF round trips |
| `cli/coders/psd.tap` | `coders/psd.tap` | merged-layer PSD round trips |
| `cli/coders/sun-pcx-farbfeld.tap` | `coders/{sun,pcx}.tap`, FARBFELD coverage | SUN/PCX/FARBFELD round trips |
| `cli/coders/qoi.tap` | `coders/qoi.tap` | QOI round trips |
| `cli/coders/rgb-variants.tap` | `coders/{bgr,gray}.tap` | raw BGR/BGRA/GRAYA/RGBO round trips |
| `cli/coders/text-coders.tap` | `coders/txt.tap` | TXT/XPM/XBM round trips |
| `cli/options/alpha.tap` | `options/alpha.tap` | `-alpha` extract/transparent/opaque |
| `cli/options/colorize.tap` | `options/colorize.tap` | `-colorize` behavior |
| `cli/options/trim.tap` | `options/trim.tap` | `-trim +repage` |
| `cli/mogrify.tap` | `mogrify.tap` | in-place `mogrify` resize/negate |
| `cli/pipe.tap` | `pipe.tap` | standard input/output pipelines |
| `cli/coders/miff.tap` | MIFF coverage | in-tree MIFF round trips |
| `cli/coders/tiff-compression.tap` | TIFF compression coverage | LZW/PackBits and multi-page TIFF |
| `cli/coders/pdf-eps.tap` | PDF/EPS coverage | write-only PDF/EPS headers |
| `cli/coders/gif-animation.tap` | GIF animation coverage | multi-frame decode and encode |
| `cli/options/fx.tap` | `-fx` coverage | expression evaluation |
| `cli/options/morphology.tap` | `-morphology` coverage | erode/dilate |
| `cli/options/draw.tap` | `-draw`/`-annotate`/`label:` coverage | vector and text rendering |
| `cli/options/auto-orient.tap` | EXIF orientation coverage | `-auto-orient` rotation |
| `cli/coders/webp-animation.tap` | animated WebP coverage | frame decode |
| `cli/options/font.tap` | `-font` BDF coverage | bitmap font rendering and `label:` |
| `cli/coders/sgi-xwd.tap` | SGI/XWD coverage | coder round trips |
| `cli/options/metadata.tap` | metadata coverage | EXIF preservation and `-strip` |
| `cli/options/distort.tap` | `-distort`/`-evaluate` coverage | SRT/Affine and evaluate operators |
| `cli/options/ttf-font.tap` | TrueType font coverage | `-font` with a TTF font |
| `cli/coders/pdf-ps-decode.tap` | PDF/EPS decoder coverage | read back own PDF/EPS output |
| `cli/options/profile.tap` | ICC `-profile` coverage | sRGB → profile conversion |
| `cli/coders/codec-ffi.tap` | FFI codec coverage | AVIF, JPEG XL, video first frame |
| `cli/coders/dds-fits.tap` | DDS/FITS coder coverage | round trips |
| `cli/options/effects.tap` | Extra ops coverage | swirl, wave, color-matrix, unique-colors |
| `cli/coders/heif-encode.tap` | HEIC/AVIF encode coverage | encode round trips |
| `cli/coders/exr-pict.tap` | EXR/PICT coder coverage | round trips |
| `cli/coders/hdr.tap` | HDR coder coverage | encode/decode |
| `cli/options/filters-more.tap` | Extra filter/sequence coverage | median, vignette, evaluate-sequence |
| `cli/options/ops-extra2.tap` | More ops coverage | separate, equalize, kuwahara, duplicate |
| `cli/coders/cin-palm-sixel.tap` | Cineon/PALM/SIXEL coder coverage | round trips |
| `cli/coders/dpx.tap` | DPX coder coverage | round trip |
| `cli/options/filter.tap` | `-filter` resize kernel coverage | point/mitchell resize |
| `cli/options/more-ops.tap` | `-statistic`/`-distort` coverage | statistic, barrel, polar |
| `cli/options/depth16.tap` | 16-bit pipeline coverage | depth preservation across PNM/TIFF and operators |
| `cli/coders/rare-coders.tap` | DCX coverage | multi-page DCX round trips |

## Intentionally skipped upstream tests

These upstream suites exercise behavior that is still not ported, so they are
not included yet:

- `policy`, `security-policy`, `delegates`, `gzip` — no policy/delegate layer.
- WebP animation writing and multi-page PSD/ICO sequences — not ported.
- Font-driven text suites with TrueType/OpenType fonts — text can use BDF
  bitmap fonts via `-font`, otherwise a built-in 5x7 bitmap font.
- Advanced coders (JPEG XL, HEIC, AVIF, JP2, raw camera formats) and PDF/PS
  decoding — not ported (PDF/EPS are write-only).
- metadata/ICC profiles — EXIF orientation is applied by `-auto-orient`;
  profiles are not preserved through the CLI.
