# AI visuals (provider-agnostic): illustration + animated cover

Use AI ONLY for clearly illustrative/decorative/metaphor visuals on a slide that is conceptual and
has no real asset. Never depict a real product/person/logo/event, and never fabricate data. Text,
logos, and the lockup are always HTML on top, so the brand stays consistent.

## Provider (decide on MERIT, then fall back gracefully)

AI illustration is provider-agnostic (default kie.ai; alternatives: Higgsfield MCP `generate_image`, or
any image-gen MCP). Do NOT pre-avoid AI based on assumed credit status. Pick each slide's visual on
DESIGN MERIT (the smart-hybrid priority); if a slide is chosen for AI, ATTEMPT it. Credit status is only
an after-the-fact fallback, never a reason to skip the design decision.

If a chosen-for-AI generation FAILS or the provider is unavailable (no `KIE_API_KEY`, no credits, or an
error), do not block and do not silently skip. Fall back gracefully and tell the user:
1. **Use Higgsfield** (`generate_image`) or another image-gen MCP with the same prompt, or top up kie.
2. **Proceed without AI** - the smart-hybrid non-AI path (real asset, concept icon, or a strong type
   layout). This is the right default for concrete content (tutorials, lists) regardless.

Phrase it like: "Slide 3 would land better with a concept illustration. Want me to generate one, or keep
the clean text version?" then continue. `python3 engine/kie.py credit` (~12 credits/image) is for
BUDGETING only, not a gate on whether to design with AI. The prompt recipe below works with any provider.

## AI as decoration is allowed (even over a real-asset slide)

The "no real asset" rule forbids FAKING real things, not all AI. A faint, clearly-abstract AI image used
as a soft BACKGROUND (blurred, low opacity) behind a slide that still shows the real asset is fine: it is
decoration, not a depiction of a real product/person/logo. Example that worked: a cover with the real
YouTube thumbnail as the hero over a faint blurred AI background for depth.

## Still illustration (default provider: kie.ai)

Client: `engine/kie.py`. Key: `KIE_API_KEY` (env var; do NOT commit it). Model
`nano-banana-2`. ~12 credits per image, so budget 2-4 per carousel and check `kie.py credit` first.

```bash
cat > /tmp/req.json <<'JSON'
{"model":"nano-banana-2","input":{"prompt":"<PROMPT>","aspect_ratio":"4:5","resolution":"2K","output_format":"png"}}
JSON
KIE_API_KEY="<key>" python3 engine/kie.py run /tmp/req.json assets/ai-<name>.png
```

**Prompt recipe (keeps it on-brand):** "Editorial conceptual illustration. <subject>. Deep navy
blue and warm gold two-tone color palette, subtle paper-grain texture, modern editorial poster
art, moody cinematic lighting, minimal. <composition note>. No text, no words, no letters, no
numbers." Always forbid text (AI renders garbled text). Use the brand's accent + dark colors from
the brand pack.
- Full-bleed cover/CTA background: `aspect_ratio "4:5"`, add "lots of empty negative space in the
  upper third for a title."
- Framed concept image (cols/viz slot): `aspect_ratio "1:1"`, "centered subject with dark negative
  space around it."

**Placement (engine classes):**
- Full-bleed (dark bookend only): `<img class="bg-img" src="assets/ai-x.png">` + `<div class="scrim bookend"></div>`, then the lockup/headline/footer on top.
- Framed colour image (light slides): `<div class="framed" style="width:..;height:.."><img src="assets/ai-x.png"></div>` (no grayscale; gold border + glow).

Reuse one strong image across the cover, a story slide, and the CTA to save credits.

## Animated cover (offered AFTER the draft, never default)

Instagram carousels accept VIDEO slides (short, muted, autoplay). For a subtle scroll-stopping
cover, animate the cover still into a slow motion loop via the Higgsfield MCP (image-to-video):
upload/reference the still, request a gentle loop (water shimmer, slow push-in), keep it short and
calm so it reads premium not gimmicky, then place it as slide 1's video. Encode to Instagram's
carousel video spec. This is an opt-in upgrade, not part of the standard render.
