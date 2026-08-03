# Design rules + layout catalog

Canvas 1080x1350 (IG 4:5). Every `slideN.html` links, in order:
`engine.css` then `brands/<brand>.css`, by ABSOLUTE `file://` paths to the engine's own location.
The absolute path matters: `engine.css` loads the Poppins fonts with `url()` paths relative to
itself, so a copied or relative-linked CSS would fall back to system fonts. `<body data-mode="light">`
or `"dark"`.

## Per-slide visual decision (the smart-hybrid core)

For each beat, choose the visual in this order:
1. **Real asset** - the thing is real (logo, thumbnail, screenshot, photo) -> use the real one.
2. **Structural HTML** - it's a relationship/sequence/number -> diagram, timeline, triad, chart.
3. **AI illustration** - it's a concept/metaphor with no real asset -> kie.ai (`reference/ai-visuals.md`).
4. **Text-only** - nothing visual adds meaning -> a strong type layout.
Text, logos, and the lockup are ALWAYS HTML on top, even over an AI background.

## Source asset rule

The carousel exists to drive people to the source, so the **real source hero must appear at least
once** - the YouTube thumbnail, or a news article's own OG/featured image. Its natural home is the
**CTA slide** ("go watch/read this"), shown as a framed `.hero.thumb` card (with a `.play` badge for
video). The cover may use it too, or an AI illustration. Never replace the source hero with AI art on
every slide, or the viewer never sees what they are being sent to.

### Photo or illustration? Choose the component BEFORE you render

`.hero.thumb img` hard-codes `filter:grayscale(1)`. That is right for a photo or a YouTube
thumbnail, and **wrong for line art**: an illustrated og:image flattens to a dead grey box that
reads as a broken image at feed size. Many company blogs use a line drawing on a soft flat colour
as their og:image, so this comes up often on article inputs.

- Photographic source image -> `class="hero thumb"` (grayscale is the house look).
- Illustration, line art, or a flat-colour title card -> **`class="hero framed"`**. `.hero` gives
  the absolute positioning, `.framed` gives the gold border and glow with no grayscale.

**Open the downloaded `assets/hero.jpg` and look at it before you choose.** Do not infer from the
URL or the filename. This is cheap to check and expensive to miss, because a grey cover slide
still renders without raising any error.

## Bookend rule

`data-mode="dark"` ONLY on the first and/or last slide. Middle slides are light. Dark bookends may
use a full-bleed image (`.bg-img` + `.scrim.bookend`) or the thumbnail hero.

## Component classes (defined in engine.css)

- **Lockup** (top-left): `.lockup` > `.badge.photo`(round avatar) + `.meta`(`.handle`,`.tag`).
- **Headline**: `.headline` (92px), `.headline.sm` (72), `.headline.xs` (60). Keyword highlight:
  wrap in `<span class="hl">` (marker behind the words). One highlight per slide. CAUTION: `.hl` is
  `white-space:nowrap` and CANNOT wrap, so keep the highlighted phrase to 1-3 words. A long
  highlighted phrase silently runs off the right edge of the canvas (clipped, no error) - always read
  the rendered PNG to confirm it fits.
- **Kicker** (eyebrow): `.kicker` (sky-blue, uppercase). `.subhead` for body. `.subhead.paren` for parentheticals.
- **Content block**: `.content` (left/right 80px); add `.mid` to vertical-center; `.center` to center text.
- **Hero**: `.hero.thumb` (rectangular thumbnail, gold border, B/W), `.hero.portrait` (round photo + gold ring),
  `.hero.thumb.duotone` (rejected, do not use). Small `.play` badge in a corner, never over a face.
- **Full-bleed art**: `.bg-img` (image) + `.scrim.bookend` (legibility gradient). Dark bookends only.
- **Framed colour illustration**: `.framed` (gold border + glow, no grayscale) for AI/illustration images.
- **Index**: `.indexno` (big number for takeaways). **Pull-quote**: `.pullquote` > `.mark`,`.q`,`.src`.
- **Triad**: `.triad` > `.tcard` > `.logo`/`.ic`/`.flagchip` + `.nm` + `.sb`.
- **Two-column**: `.cols.mid` > `.txt` + `.viz` (the `.viz` holds a `.viz-card` or a `.framed` image).
- **Flow diagram**: `.flow` > `.fnode`(`.accent` to emphasize) + `.arrow`. **Timeline**: `.steps` > `.step`(`.now` to emphasize).
- **CTA button**: `.btn`. **Partner chip**: `.partner` (`.lbl` + real logo img). **Footer**: `.footer`. **Page no**: `.pageno`. **Swipe**: `.swipe`. **Grid**: `.grid.fade`.

## Layout catalog (which layout per beat)

- **Cover** (dark bookend): lockup + big headline + hero (thumbnail, OR full-bleed AI art, OR the real thumbnail over a faint blurred AI background for depth) + footer CTA.
- **Takeaway**: `.indexno` + `.headline.sm` + `.subhead`, often `.content.mid`.
- **Pull-quote / fable**: a quote, or a `.framed` illustration + short bold quote.
- **Concept + art (cols)**: `.cols.mid` text left, `.viz` right (icon, real logo, or `.framed` AI art).
- **Comparison/triad**: three `.tcard`s (real logos where the entities are real).
- **Process/relationship**: `.flow`. **Chronology**: `.steps` timeline.
- **CTA** (dark bookend): centered headline + `.btn` + handle.

## Real-logo sourcing (rule 1)

Fetch the actual official mark, never draw one. Two sources, in this order:
1. **Wikimedia Commons (most reliable, including big brands).** Look up the file via the API, then
   fetch the returned SVG url, e.g.:
   `curl -sL "https://commons.wikimedia.org/w/api.php?action=query&format=json&prop=imageinfo&iiprop=url&titles=File:Slack_icon_2019.svg"`
   then download the `url` it returns. Most well-known logos live here.
2. **Simple Icons** for smaller/dev brands: `https://cdn.simpleicons.org/<slug>/<hexcolor>`.
   WARNING: Simple Icons 404s or returns a 0-byte file for many big trademarks (Slack, Salesforce,
   Oracle, Adobe, OpenAI, and more). Do not rely on it for major brands; use Wikimedia for those.

**Always verify the fetched SVG is non-empty (not 0 bytes) before using it** - a silent 0-byte file
renders as nothing and you will not get an error. Never ship a 0-byte logo and never fabricate one.
A Wikimedia mark that comes black or multicolor can be recolored to a monochrome brand by setting
`fill="<brand hex>"` on the `<svg>` element (fill is inherited by child paths). Save to
`engine/brands/logos/`, copy into the per-content `assets/`. If no real logo exists for an entity
(e.g. a model name), use a generic concept icon or a styled text token.

## Render

`bash <skill-dir>/engine/render.sh "<content-folder>"`
-> `out/slideN.png`. Then render the contact sheet for QC.
