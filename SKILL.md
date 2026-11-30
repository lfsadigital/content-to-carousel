---
name: content-to-carousel
description: >-
  Turn any piece of content into a polished, on-brand Instagram carousel (1080x1350 slides +
  caption + hashtags + alt text), rendered locally with the carousel engine. Inputs can be a
  YouTube video URL, a news article or blog URL, or pasted text/a link. Use this whenever the
  user wants to make an Instagram carousel, repurpose a video or article into slides, create a
  "swipe" post, turn a link or transcript into slides, or produce social slides from content,
  even if they just paste a URL and say "make a carousel" or "turn this into slides". It
  self-onboards a new brand if no brand pack exists, adapts to a reference carousel style the
  user provides, and uses AI illustration only where a slide is conceptual and has no real
  asset. Always prefer this skill over hand-rolling slide images.
---

# Content to Carousel

Turn a video, article, or text into an on-brand Instagram carousel, with the human approving
twice before anything ships. You are the brain (decide the story, copy, layout, and which visual
each slide needs); the **engine** is the hands (renders HTML to 1080x1350 PNGs). Compose, do not
duplicate: reuse the bundled **engine** (and the optional **`copywriting`** skill if installed).

## The engine (reuse, never recreate)

The engine is bundled inside this skill at **`engine/`** (relative to this skill's own directory).
When the skill runs you are told its base directory, so resolve `<skill-dir>/engine/` and use it for
every engine file: `engine/engine.css` (structure + component classes, tokens as CSS vars),
`engine/brands/<brand>.css` (brand tokens), `engine/render.sh <dir>` (renders every `slideN.html` in
`<dir>` to `out/`), `engine/templates/`, `engine/fonts/` (Poppins), `engine/kie.py` (optional AI
illustration client). Slide HTML must link the engine CSS by its ABSOLUTE path on this machine
(compute it from the skill base dir) so a slide renders from any folder. Never invent a new engine.
Full design system + class list: read `reference/design-rules.md`.

## Pipeline (one carousel)

```
Gate 0 onboard -> ingest -> beats (GATE 1) -> build (smart-hybrid visuals) -> render
   -> QC critic -> caption -> present (GATE 2) -> offer upgrades -> export -> publish
```

Work in a per-content folder `carousels/<YYYY-MM-DD>-<slug>/` (`source.json`,
`slideN.html`, `out/`, `assets/`, `caption.md`, `final-jpg/`). Keep a short `JOURNEY.md` of
decisions beside the output. Never delete; move rejects to `_archive/`.

### Gate 0 - Onboarding (before anything else)

Look for a brand pack at `engine/brands/<brand>.css` + `engine/brands/<brand>.brand.json`. If one
exists, load it and continue silently. On a fresh install there is none yet (only an
`example-lfsa.css` to learn from), so you cannot make on-brand slides: STOP and onboard. Read
`reference/brand-pack.md` and ask the user for exactly what it lists (brand, source, voice, CTA).
ALSO proactively ask: "Do you have a carousel **style** you want to match? Send a screenshot, or
I'll use a clean default." If they give one, read `reference/style-reference.md` and adapt; if not,
use the default style. Then build their pack and continue. Never guess a brand.

### Step 1 - Ingest (any input)

Detect input type, normalize to `source.json` (schema + commands in `reference/ingest.md`):
- **YouTube URL** -> transcript via tiered fallback (free `yt-dlp` auto-sub, then manual/other-language subs, then an optional paid Apify actor; NEVER the description) + title + thumbnail.
- **Article / blog URL** -> main text + title + author/site + the article's own OG/featured image.
- **Pasted text / link** -> use the text; ask for title/source if unclear.

The CTA adapts to the source (video -> "Watch the full video"; article -> "Read the full piece").

### Step 2 - Beats (GATE 1)

Read the content. Propose 5-7 takeaway beats mapped to **cover -> takeaways -> CTA**, one idea per
slide. Craft the beat headlines with the **`copywriting`** skill (they become the slide headlines, so
they are copy too, never hand-write them). Show the beat list (one line each) and get approval BEFORE
building. Cheapest place to course-correct, so never skip it.

### Step 3 - Build slides (smart-hybrid visuals)

For EACH slide, pick the visual the same way a good designer would, in this priority order:

1. **Real asset** if the slide refers to something real: a logo (fetch the official mark), the
   YouTube thumbnail, a real screenshot/keyframe (tutorials), a real photo. Real things must BE
   real. See `reference/design-rules.md` for layouts and real-logo sourcing.
2. **Structural HTML** for relationships/sequence/data: a diagram, timeline, triad, or a
   real-data chart. Deterministic and crisp.
3. **AI illustration** ONLY when the slide is conceptual/metaphorical and has no real asset (e.g.
   a fable scene, "a leaked file", an abstract idea). Per `reference/ai-visuals.md`, FIRST check the
   provider is available (kie.ai key + credits); if it is not, TELL the user and offer alternatives
   (top up kie, use Higgsfield, or proceed with a clean non-AI visual) instead of silently skipping.
   The authenticity rule: AI may make clearly illustrative/decorative visuals, NEVER depict a real
   product/person/logo/event or fabricate data.
4. **Text-only** is always a fine default when no visual adds meaning.

Text, logos, and the brand lockup are ALWAYS HTML rendered on top, even over an AI background, so
the brand never drifts. Build each `slideN.html` and link the engine via absolute `file://` paths
to `<skill-dir>/engine/engine.css` then `<skill-dir>/engine/brands/<brand>.css`.

### Step 4 - Render + QC

`bash <skill-dir>/engine/render.sh "<folder>"`, build + read back the contact sheet, run the
checklist in `reference/qc-critic.md` (overflow, contrast, empty space, word counts, em-dash scan,
logo authenticity, rule compliance). Fix and re-render before showing the user.

### Step 5 - Caption (REQUIRED: use the `copywriting` skill)

ALWAYS craft the caption with the **`copywriting`** skill; never hand-write it. If it is not installed,
install it first: `npx skills add coreyhaines31/marketingskills@copywriting -g`. Pass it the content + the
approved beats + the brand voice, then apply the guardrails on top (no em dashes, max 5 hashtags, claims
trace to the source) + one alt text per slide describing the ACTUAL rendered slides. Save `caption.md`.
Only if it genuinely cannot be installed, fall back to `reference/voice-and-copy.md` and tell the user to
install it. Details: `reference/voice-and-copy.md`.

### Step 6 - Present (GATE 2)

Show the contact sheet + caption. Iterate conversationally; edit only the affected slide and
re-render just that one. Rejects -> `_archive/`, never deleted.

### Step 7 - Offer upgrades (after the draft is approved)

Only now, suggest optional extras as one-click upgrades, so the default stays fast and cheap:
- a **Reel** (always offer this one first): the approved slides become a 1080x1920 video for
  Reels / Shorts / TikTok with `engine/reel.sh`. Free, local, no new copy, about 1-2 minutes to
  render. Needs `ffmpeg`. Read `reference/reel.md` before running it.
- an **animated cover** (subtle motion loop via Higgsfield image-to-video, as a carousel video
  slide), and/or
- **extra AI art** on a slide the user wants lifted.
See `reference/reel.md` and `reference/ai-visuals.md` (Animated cover section). Never do these unasked.

### Step 8 - Export + publish

Export PNG -> Instagram-ready JPEG (and `reel/reel.mp4` if the user took the Reel); optionally
create a Postiz DRAFT. Never auto-post.
`reference/publishing.md`.

## Hard rules (enforced every time - learned through real review)

1. **Real logos only.** Fetch the official mark; never fabricate/approximate one. Generic concept
   icons (shield, document, chip, arrow) are fine. Photos and screenshots must be real.
2. **AI authenticity.** AI art only for clearly illustrative/decorative/metaphor visuals; never to
   depict a real product/person/logo/event or invent data.
3. **A visual element on every slide.**
4. **Dark mode only as the first and/or last slide** (bookends). Middle slides stay light.
5. **Never cover a face with a play badge.** Small corner badge or omit for photo heroes.
6. **No em dashes anywhere.** Periods/commas only.
7. **Copy matches the source.** Every claim traces to the transcript/article. No outside facts.
8. **Max 5 hashtags**, the most relevant, in the first comment.
9. **Two human gates** (beats, then the rendered set). Ask before building. Never auto-post.
10. **All copy via the `copywriting` skill.** Beat headlines, hooks, and the caption are crafted with the `copywriting` skill, never hand-written; install `coreyhaines31/marketingskills@copywriting` if missing.

## Reference files (read at the matching step)

- `reference/brand-pack.md` - Gate 0 onboarding: what to ask, how to build a brand pack, pulling colours from a website.
- `reference/ingest.md` - per-input ingestion commands + the `source.json` schema.
- `reference/design-rules.md` - design system, layout catalog, hero modes, real-logo sourcing, the per-slide visual decision, how to write `slideN.html`.
- `reference/ai-visuals.md` - kie.ai illustration recipe (navy/gold prompt, full-bleed bg + scrim, framed illustration, credit cost) and the animated-cover upgrade via Higgsfield.
- `reference/voice-and-copy.md` - voice, hook frameworks, hashtags, alt text (copywriting skill optional).
- `reference/qc-critic.md` - the QC checklist run after render.
- `reference/style-reference.md` - adapting to a user-supplied reference carousel.
- `reference/publishing.md` - JPEG export + Postiz draft + Instagram constraints.
- `reference/reel.md` - the Reel export (`engine/reel.sh`): options, timing, QC, posting notes.

## This is the distributable bundle

This copy is self-contained: the engine is bundled in `engine/` and every path resolves to this
skill's own directory, so it runs on any machine with Claude Code + Google Chrome + Python/yt-dlp.
New brand = a brand pack swap (the Gate 0 onboarding builds it). A different visual style = new
templates (real design work; use `reference/style-reference.md`). Install + first-run setup: see
`README.md`.
