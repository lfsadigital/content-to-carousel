# QC critic - run after every render, before showing the user

Render the contact sheet and READ IT BACK (actually look at the pixels). Then check each slide
against this list. Fix and re-render until all pass. This is what keeps quality high when the
skill runs semi-unattended.

## Per-slide checks

- **No overflow / clipping** - text fits, nothing runs off the 1080x1350 canvas or out of a card.
- **Contrast / legibility** - every word is readable against its background. Over an AI image or
  thumbnail, the scrim must be dark enough. Highlighted words readable (navy on gold).
- **Not top-heavy** - content is vertically balanced; no large dead zone (use `.content.mid`).
- **Word count** - headline is tight (aim <= ~10 words); body <= ~3 short lines.
- **One highlight** per slide, 1-3 words; confirm it fits on ONE line (the highlight cannot wrap and silently runs off-canvas if too long).
- **Visual present** - the slide has a real asset, diagram, illustration, or a strong type layout.

## Rule-compliance checks (the non-negotiables)

- **Real logos** - any brand mark is the real official logo, not a fabricated one, and each fetched SVG is non-empty (a 0-byte logo renders as nothing).
- **AI authenticity** - AI art is only on conceptual slides, never depicting a real thing.
- **Bookends** - dark mode only on slide 1 and/or the last slide.
- **No play badge over a face.**
- **No em or en dashes** anywhere. Scan the WHOLE caption file (including its title/headings), all slide HTML, and the brand JSON. Zero allowed.
- **Claims trace to the source.**
- **Source asset shown** - the real thumbnail (video) or OG image (article) appears at least once, usually on the CTA slide. If AI art took over every slide and the source hero is nowhere, fix it.
- **Cohesion** - the slides read as one set, however many (consistent lockup, type, spacing).

Note: `render.sh` hides Chrome's output, so a broken slide (missing asset, 404 CSS) renders
SILENTLY with no warning. Reading the pixels is the only way to catch it, and a suspiciously tiny
PNG means a failed render. There is no per-slide flag: fix the slide and re-run `render.sh` on the
folder (it re-renders all; cheap and fine). Only present to the user once the set passes.
