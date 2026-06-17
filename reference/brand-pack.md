# Brand pack - Gate 0 onboarding

A brand pack is what makes slides on-brand. If `engine/brands/<brand>.css` +
`<brand>.brand.json` already exist, use them. If not, you cannot proceed on-brand: ask the user
for the items below, build the pack, confirm, then continue. Tell the user plainly that you need
these and why (so a new user understands what the skill requires).

## Ask the user for

1. **Brand name + handles** - display name, Instagram handle, YouTube handle/channel.
2. **Colours** - brand hex values, OR a website to pull them from (offer this; see below).
3. **Logo / avatar** - a file for the lockup badge. If none, offer to use their channel avatar.
4. **Voice** - tone, do/don'ts, audience. (The `copywriting` skill handles craft; this aims it.)
5. **CTA** - default call to action and where it points.
6. **Source** - their channel ID for monitoring, or they pass a URL per carousel.
7. **Publishing** - do they want a Postiz draft? (needs an IG Business/Creator account connected.)
8. **Style (optional)** - a screenshot of a carousel whose look they want to match. If none, use the clean default. See `reference/style-reference.md`. Ask this proactively during onboarding.

## Pull colours from a website

```bash
curl -sL "<site>" -o /tmp/site.html
grep -oE '#[0-9a-fA-F]{6}' /tmp/site.html | sort | uniq -c | sort -rn | head
```
Identify the dark/ink, the accent, and a secondary. Confirm with the user before locking.

## Build the pack (mirror the `lfsa` example)

- `engine/brands/<name>.css` - copy `engine/brands/example-lfsa.css` and set ALL of these tokens for
  BOTH `[data-mode="light"]` and `[data-mode="dark"]`. The engine renders with wrong fallbacks if any
  are missing, so do not set only 3 colours:
  `--bg` (page), `--bg-2` (secondary surface), `--grid` + `--grid-strong` (graph-paper lines),
  `--ink` (main text), `--ink-soft` (body text), `--muted` (captions/page numbers),
  `--accent` (the one punchy colour), `--accent-deep` (a shade darker),
  `--ink-on-accent` (text that sits ON the accent), `--secondary` (kickers), `--card` (card bg),
  `--hairline` (borders), `--hero-glow` (glow behind hero/buttons).
  **`--ink-on-accent` is load-bearing:** it colours BOTH the button text AND the highlighter text.
  Pick it for contrast against the accent (dark text on a light accent, light text on a dark accent),
  or every highlight comes out unreadable.
  Derive them from the few base colours collected: `--bg` from white/near-white (light) and the dark
  brand colour (dark); `--ink` = the dark brand colour (light mode) / white (dark mode);
  `--grid`/`--hairline` = ink at low opacity; `--muted`/`--ink-soft` = greys; `--accent-deep` = a
  shade darker than accent; `--hero-glow` = accent at ~50% alpha.
- `engine/brands/<name>.brand.json` - copy the complete worked example `engine/brands/example-lfsa.brand.json`
  and edit the values. Keep every field.
- Logos: fetch the brand's real logos at runtime into `engine/brands/logos/` (see design-rules.md
  "Real-logo sourcing"); verify each is non-empty before use.
- CTA: the brand's CTA in the pack OVERRIDES the generic per-input default ("Watch the full video" /
  "Read the full piece").

Default font is the bundled Poppins; only add a custom font if the brand requires it (bundle the
woff2 into `engine/fonts/` so it renders without installs).
