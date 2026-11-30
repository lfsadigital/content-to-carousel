# content-to-carousel

A Claude Code skill that turns a **YouTube video, a news article, or pasted text** into a polished,
on-brand **Instagram carousel** - 1080×1350 slides + caption + hashtags + alt text - rendered
locally. Real logos, your colours, your face, AI illustration only where a slide needs a concept.
Then, if you want, the same approved slides become a **vertical Reel** (1080×1920 MP4 for Reels,
Shorts and TikTok). You approve every one before anything posts.

## Requirements

- **Claude Code** (desktop or CLI).
- **Google Chrome** (used headless to render the slides).
- **ffmpeg** for the optional Reel export (`brew install ffmpeg`, `sudo apt install ffmpeg`, or `winget install ffmpeg`). Not needed for carousels.
- **Python 3** with **yt-dlp** (`pip install yt-dlp` or `brew install yt-dlp`) for YouTube transcripts. On Linux/Windows also `pip install pillow` for JPEG export (macOS uses built-in `sips`).
- **The `copywriting` skill** (the carousel writes every caption and headline with it): install once with `npx skills add coreyhaines31/marketingskills@copywriting -g`.
- Tested on **macOS**. Linux works (Chrome auto-detected); Windows via Git Bash is best-effort.
- Optional: an AI image provider for concept illustrations, either **kie.ai** (default) or **Higgsfield**, and a **Postiz** account (auto-draft to Instagram). The core works without any of these; if a provider is unavailable the skill tells you and offers alternatives.

## Install

One line, via the skills CLI:

```bash
npx skills add lfsadigital/content-to-carousel -g
```
(The `-g` installs it globally, so it works in every Claude Code session. Drop `-g` to install only into the current project.)

Or manually: copy this folder to `~/.claude/skills/content-to-carousel/`.

(The skill works from the slash menu and in conversation even if it does not appear in the desktop
Customize → Skills panel - that panel only lists plugin skills, a known Claude Code limitation.)

## First run (one-time setup)

Just ask for a carousel:

```
make a carousel from https://youtu.be/VIDEO_ID
```

The first time, it onboards your brand - it asks for your brand name, Instagram + YouTube handles,
colours (or just your website and it pulls them), a logo/avatar, your voice + CTA, and your channel.
It builds your brand pack once, then every future carousel uses it. There is an `example-lfsa.css`
in `engine/brands/` to learn from.

## Use it

- `make a carousel from <youtube url>`
- `make a carousel from <article url>`
- `make a carousel from this:` *(paste text)*
- Hand it a screenshot of a carousel style you like and it adapts.

It proposes the slide takeaways first (you approve), builds + renders, writes the caption, shows you
the set (you approve), then exports Instagram-ready JPEGs. Nothing posts without you.

After you approve the set it offers a **Reel**: a 25-35s vertical video of the same slides with a
slow push-in, swipe transitions and a progress bar, plus a cover frame. Or run it yourself:
`bash engine/reel.sh <carousel folder> --accent "#F5C518"` (add `--music track.mp3` for an
audio bed). See `reference/reel.md`.

## Optional automation

`scripts/next-unprocessed-video.sh` (+ a Claude Code scheduled task) can watch your channel and
pre-draft a carousel for each new long-form video. `scripts/postiz-draft.sh` turns an approved set
into a Postiz draft. See `reference/publishing.md`.

## What's inside

- `SKILL.md` - the operating manual.
- `reference/` - design rules, ingestion, voice/copy, QC checklist, AI visuals, style adaptation, publishing.
- `engine/` - the render engine (CSS components, `render.sh`, `reel.sh`, bundled Poppins fonts, optional `kie.py`).
- `scripts/` - channel detection + Postiz draft helpers.

## Hard rules baked in

Real logos only (never fabricated) · a visual on every slide · dark slides only as bookends · the
real source thumbnail always appears · no em dashes · max 5 hashtags · claims trace to the source ·
two human approval gates, never auto-post.

## License

This skill is released under the MIT License (see `LICENSE`). The bundled Poppins fonts are under the SIL Open Font License 1.1 (see `engine/fonts/OFL.txt`).
