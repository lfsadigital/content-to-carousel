# Reel export (offered AFTER Gate 2, never default)

One approved carousel becomes a second post: a vertical video for Instagram Reels, YouTube
Shorts and TikTok. It uses the exact slides the user already approved, so it needs no new
copy, no new approval of content and no AI credits.

## What it makes

`engine/reel.sh <carousel_dir>` reads `out/slideN.png` (from `render.sh`) and writes:

- `reel/reel.mp4`: 1080x1920, 30fps, H.264 + AAC, `+faststart` (uploads cleanly everywhere).
- `reel/reel-cover.jpg`: slide 1 as a 9:16 frame, for the Reels cover picker.

Each 1080x1350 slide sits in the middle of the 9:16 frame on its own background colour
(sampled from the slide's corner), so dark and light slides both look native, not letterboxed.
Every slide gets a slow push-in, slides change with a swipe-style transition, and a thin
progress bar fills along the bottom of the slide area.

Timing is automatic: the cover and the last slide (CTA) get 3s, and middle slides get 2.2s +
0.08s per word on the slide (from `slideN.html`), between 2.5s and 5s. A typical 7-8 slide
carousel lands at 25-35s.

## How to run it

```bash
bash <skill-dir>/engine/reel.sh "<carousel_dir>" --accent "<brand accent hex>"
```

Options:
- `--accent "#HEX"`: progress-bar colour. Use the brand's accent from `<brand>.brand.json`.
- `--music <file>`: optional audio bed, faded in and out and trimmed to length. Default is a
  silent track, because trending audio added in the Instagram app reaches more people. Only use
  music the user owns or has licensed.
- `--seconds N`: fixed seconds per slide instead of the word-count timing.
- `--transition slideleft|fade|none`: default `slideleft` (reads as a swipe).
- `--no-bar`: no progress bar.

Rendering takes about 1-2 minutes for 8 slides. Run it in the background if your environment
allows, and tell the user it is running.

## QC before showing it

1. The script verifies size and duration itself and fails loudly. Never present a reel after a `FAIL:` line.
2. Pull 4 frames (cover, a middle slide, mid-transition, last) and look at them:
   `ffmpeg -ss <t> -i reel/reel.mp4 -frames:v 1 frame.png`
   Check nothing important sits at the very bottom of the slide (the progress bar is just below it).
3. Show the user `reel-cover.jpg` plus the frames, and the total length.

## Posting notes (put these in your reply)

- Post the reel as its own post a day or two after the carousel, not at the same time.
- Reuse the caption, but swap "swipe" language for "watch" language, and swap the CTA if it says "swipe".
- Add audio in the app (trending sound at low volume) if no `--music` was used.
- Keep text-only reels short: if it runs over 35s, offer `--seconds 3`.

## Requirements

`ffmpeg` 4.3+ (`brew install ffmpeg`, `sudo apt install ffmpeg`, or `winget install ffmpeg`).
If it is missing, say so and give the install line. Do not try another tool.
