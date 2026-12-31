# svg

Pure-Blood SVG 1.1 parser and analytic anti-aliased RGBA8 CPU renderer (`namespace svg`).

**Status:** alpha · `caps: []` · zero `unsafe` · zero FFI · reuses `pkg/xml`

Vendored into bloodymagick from the Blood v0.0.28 tree (`pkg/svg`). Local additions are
`<text>` / `<tspan>` support (`text.blood`), which renders runs with the project's built-in 5x7
bitmap glyph font, plus CSS styling (`style="..."` and `<style>` tag/class/id selectors),
`<pattern>` fills, luminance `<mask>`s and `<filter>` chains with `feGaussianBlur`, `feBlend`,
`feOffset`, `feColorMatrix`, `feFlood`, `feComposite`, `feMorphology` and `feMerge`/`feMergeNode`.
`<script>` elements are parsed and safely ignored: their content is never executed or painted.

## Usage

Render an SVG directly to a tightly packed straight RGBA8 `Surface`. Pass `0` for `width` or
`height` to use the document's intrinsic size or `viewBox` (preserving aspect ratio when only one
side is given).

```blood
fn render_icon(doc: [u8]) -> svg.Surface fails { svg.Error } {
    svg.render(doc, 64, 64)?
}
```

To encode the rendered pixels as PNG, hand the straight RGBA8 buffer to `pkg/image`:

```blood
fn render_png(doc: [u8]) -> Vec<u8> fails { svg.Error, image.Error } {
    let surf = svg.render(doc, 256, 256)?
    image.png_encode(image.Image {
        w: surf.width.to_u32(),
        h: surf.height.to_u32(),
        pixels: move surf.pixels,
    })?
}
```

For repeated renders without reallocating scratch buffers, allocate once with
`svg.svg_context_new()` and `svg.canvas_try_new(vp.width, vp.height)`, call
`svg.render_svg_into(...)`, and convert the premultiplied canvas with `svg.canvas_to_rgba8`.
Unlike `render` and `render_with_background` (which fail with `Error.LimitExceeded`),
`render_svg_into` cannot fail: exceeding the XML event or attribute cap renders only the scanned
prefix and skips definition indexing (disabling gradients, patterns, masks, filters and `<use>`).

## Supported vs Missing

| Area | Supported | Missing |
|---|---|---|
| **Paths** | SVG 1.1 `d` (`M/L/H/V/C/S/Q/T/A/Z`, absolute and relative, implicit repeats, compact numbers/arc flags, implicit moveto after `Z`, XML entities) | — |
| **Shapes** | `<rect>` (`rx`/`ry`), `<circle>`, `<ellipse>`, `<line>`, `<polyline>`, `<polygon>` | — |
| **Transforms** | `matrix`, `translate`, `scale`, `rotate`, `skewX`, `skewY` with finiteness guards | — |
| **Colors & Fills** | `#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa`, `rgb()`, `rgba()`, `transparent`, `none`, `currentColor`, all 148 SVG 1.1 / CSS3 named colors, `url(#id)` fallback paint, `fill-opacity`, `fill-rule` (`nonzero`, `evenodd`) | `hsl()` / `hsla()` |
| **Gradients** | `<linearGradient>` (`userSpaceOnUse`, `objectBoundingBox`, `pad`/`reflect`/`repeat`, `gradientTransform`, `href` inheritance up to 64 hops, `<stop>`) | `<radialGradient>` |
| **Strokes** | `stroke`, `stroke-opacity`, `stroke-width`, `stroke-linecap` (`butt`, `round`, `square`), `stroke-linejoin` (`miter`, `round`, `bevel`), `stroke-miterlimit` | `stroke-dasharray`, `stroke-dashoffset` |
| **Styling** | Presentation attributes, inline `style="..."`, `<style>` stylesheets with simple element / `.class` / `#id` selectors (cascade: presentation attributes < CSS rules by specificity/source order < inline style; `!important`), `<g>`/`<svg>`/`<a>` inheritance, `display="none"`, `visibility` | Full CSS (combinators, pseudo-classes, attribute selectors, `@media`, inheritance of non-inherited properties), `<style>` `type`/`media` handling |
| **Viewport & Clipping** | `width`/`height` (`px`, `pt`, `pc`, `mm`, `cm`, `in`, `%`), `viewBox`, `preserveAspectRatio`, nested `<svg>` / `<symbol>` viewports with outward-rounded axis-aligned pixel-rect clipping (`overflow="visible"` or `"auto"` disables clipping) | `<clipPath>` geometry clipping, non-axis-aligned viewport clips |
| **Compositing** | Offscreen premultiplied layers for group `opacity`, `<pattern>` fills (`userSpaceOnUse` / `objectBoundingBox`, `patternTransform`), luminance `<mask>`, `<filter>` chains applied to the isolated element/group layer: `feGaussianBlur` (`stdDeviation`), `feOffset` (`dx`/`dy`), `feColorMatrix` (`matrix`/`saturate`/`luminanceToAlpha`), `feFlood` (`flood-color`/`flood-opacity`), `feComposite` (`over`/`in`/`out`/`atop`/`xor`), `feBlend` (`normal`/`multiply`/`screen`/`overlay`/`darken`/`lighten`/`color-dodge`/`color-burn`/`hard-light`/`soft-light`/`difference`/`exclusion`), `feMorphology` (`erode`/`dilate`), and `feMerge`/`feMergeNode` with named `result`/`in` inputs (`SourceGraphic`, `SourceAlpha`) | `feImage`, `feTurbulence`, `feDisplacementMap`, `feTile`, `feDropShadow`, `feComposite` `arithmetic`, filter-region cropping, `color-interpolation-filters` |
| **Reuse & Safety** | `<defs>`, `<symbol>`, `<use href="#...">` / `xlink:href` with cycle/ancestor guard, max depth 16; `<script>` parsed and ignored (never executed, never painted as text); per-render budgets of 1M element visits, 8M path-command units (covering parsed path commands, attribute counts, and scanned tag/attribute bytes at 1 unit per 64 bytes) and 64M derived path segments (rendering stops there and keeps what is painted); 1,048,576 commands per path and edges per fill; bounded XML 1.0 via `pkg/xml` (XML errors, including duplicate attributes, stop scanning rather than failing) and 2,097,152 events / 4,194,304 attributes per document (`render` / `render_with_background` fail with `Error.LimitExceeded`; `render_svg_into` renders the scanned prefix and skips definitions); 32,768 side / 256 MiB RGBA8 cap; cubic flattener drain | External references, DTD entity expansion (intentionally disabled) |
| **Text & Media** | `<text>` and `<tspan>` painted with the 5x7 bitmap glyph font shared with `bloodymagick` (`x`, `y` baseline, `font-size` and `text-anchor` via attributes or CSS, fill/opacity/transform/fill-rule inheritance, XML entities, SVG whitespace collapsing; glyphs are filled rectangles, no outlines) | Real font outlines, `dx` / `dy` / `rotate`, `letter-spacing` / `textLength`, `<textPath>`, `<marker>`, `<image>`, animations, script execution |
| **Output** | Straight RGBA8 `Surface`, premultiplied `Canvas`; optional PNG/WebP/JPEG via `pkg/image` | Built-in image file encoders |

## Tests

```sh
blood test pkg/svg/
```
