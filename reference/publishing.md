# Publishing - export + Postiz draft

## Export to Instagram-ready JPEG (v1, always)

```bash
# Cross-platform PNG -> Instagram-ready JPEG: use macOS `sips` if present, else Pillow.
mkdir -p final-jpg
for p in out/slide*.png; do
  out="final-jpg/$(basename "${p%.png}").jpg"
  if command -v sips >/dev/null 2>&1; then
    sips -s format jpeg -s formatOptions 90 "$p" --out "$out" >/dev/null 2>&1
  else
    python3 -c "from PIL import Image; Image.open('$p').convert('RGB').save('$out','JPEG',quality=90)"
  fi
done
```
(macOS has `sips` built in; on Linux/Windows install Pillow once: `pip install pillow`.)
Deliver `final-jpg/slide1..N.jpg` + `caption.md`. The user uploads all the slides in order, pastes
the caption, drops the hashtags as the first comment, and adds the alt text per slide. This is the
default, zero-risk hand-off.

## Postiz draft (v2, optional, on request)

Create an Instagram carousel DRAFT with the `postiz` CLI (never publish; keep the human gate).
Good news: **Postiz hosts the media itself** (`postiz upload` returns a cdn.postiz.com URL), so no
separate image host is needed.

Prereqs: `POSTIZ_API_KEY` in the env, the `postiz` CLI installed (`npm i -g postiz`), and the
brand's Instagram connected in Postiz as a **Business/Creator** account. Limits: <=10 images,
caption <=2200 chars.

Use the bundled script: `POSTIZ_API_KEY=... bash scripts/postiz-draft.sh <content-folder>`. It
finds the Instagram integration id, uploads each `final-jpg/slideN.jpg`, pulls the caption +
first-comment hashtags from `caption.md`, then runs `postiz posts:create -t draft -m "<urls>" -c
"<caption>" -c "<hashtags>" --settings '{"post_type":"post"}' -i <ig-id>`. The `-t draft` flag
means it never publishes. Confirm the draft in Postiz before anyone posts.

## Animated cover

If the user accepted the animated-cover upgrade, slide 1 becomes a short muted video that meets
Instagram's carousel video spec; the rest stay JPEG. See `reference/ai-visuals.md`.
