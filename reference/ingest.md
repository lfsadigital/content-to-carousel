# Ingest - any input to source.json

Detect the input type, gather the content + a real hero candidate, and write `source.json` into
the content folder. The rest of the pipeline reads only `source.json`, so it is input-agnostic.

## YouTube video (URL)

Get a REAL transcript using the tiered fallback below, in order. NEVER substitute the video
description, title, or chapters for the transcript. The description is not what the video
says, and drafting from it produces a carousel that does not match the video. If no real
transcript can be obtained, go to TIER 5. Do not fabricate content from metadata.

```bash
# TIER 1 (free, default): auto-generated captions
yt-dlp --skip-download --write-auto-sub --sub-lang en --sub-format vtt -o "%(id)s.%(ext)s" "<URL>"

# TIER 2 (free): human/uploaded subs and other English variants
yt-dlp --skip-download --write-subs --sub-langs "en.*" --sub-format vtt -o "%(id)s.%(ext)s" "<URL>"
# inspect available tracks if unsure (then grab one; translate non-English text downstream):
yt-dlp --list-subs "<URL>"

# metadata (title, channel, upload date, thumbnail): for those FIELDS only, NEVER as content.text
yt-dlp --skip-download --print-json "<URL>" > meta.json
```
Strip the VTT to plain text for `content.text`. Thumbnail: `https://i.ytimg.com/vi/<ID>/maxresdefault.jpg`
(fallback `hqdefault.jpg`). To resolve a channel for monitoring: the channel page og:image is the
avatar; RSS is `https://www.youtube.com/feeds/videos.xml?channel_id=<UC...>`.

**TIER 4 (paid fallback, ONLY if tiers 1-2 returned nothing): an Apify transcript actor.**
This is the only non-free ingest path, so it is OPT-IN. It costs about one cent per video and
only fires on the rare caption-less video. If neither an Apify connector nor an `APIFY_TOKEN`
is available, skip straight to TIER 5.
- Headless and portable (set `APIFY_TOKEN` in the env first):
  ```bash
  curl -s -X POST \
    "https://api.apify.com/v2/acts/pintostudio~youtube-transcript-scraper/run-sync-get-dataset-items?token=$APIFY_TOKEN" \
    -H 'content-type: application/json' \
    -d '{"videoUrl":"<URL>","targetLanguage":"en"}'
  ```
  Read the transcript text out of the returned dataset items into `content.text`.
- Good current actors (compare usage, price, and input schema, then run with the video URL):
  `pintostudio/youtube-transcript-scraper`, `starvibe/youtube-video-transcript`,
  `karamelo/youtube-transcripts`. With an Apify connector, fetch the actor input schema first,
  then run it.

**TIER 5 (last resort): no transcript obtained.**
- Interactive run: ask the user to paste the transcript or the key points, then continue.
- Unattended run (nightly routine): do NOT draft this video. Note it in the daily note
  ("no transcript for <id>, skipped"), and mark it processed so the queue advances to newer
  videos. The daily-note line is your cue to make that one by hand.

## News article / blog (URL)

Fetch the page and extract the main article text, title, author/site name, and the article's own
`og:image` (a REAL asset, use it as the hero, do not AI-fake it). Use WebFetch or a readability
pass. Keep the source link for the CTA ("Read the full piece").

If the article has NO og:image or lead image (common on wikis and plain posts), do NOT fabricate
one. Fall back in this order: (1) the publication's own real logo (fetch it), (2) a real logo of an
entity actually named in the article, (3) a type-driven cover with no photographic hero. Set
`hero.type` in source.json to match what you used (e.g. `"og-image"`, `"logo"`, or `"none"`).

### When the site blocks you (403)

Some publishers block automated fetches. openai.com, for example, returns HTTP 403 to WebFetch, to
plain `curl` with a browser User-Agent, and to the Apify rag-web-browser (confirmed 2026-08-02).
Never fall back to drafting from the title, the URL slug, or the og:description. That is the
article-side version of the "never use the video description" rule above, and it produces a carousel
that does not match the piece. Work down this ladder instead:

```bash
# TIER 1 (default): WebFetch on the URL.

# TIER 2: curl with a real browser User-Agent. Fixes sites that only block the default agent.
curl -sL --max-time 45 -A "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 \
(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36" "<URL>"
```

**TIER 3: a search-API fetch tool**, if one is connected. Exa's `web_fetch_exa` returned the full
openai.com body text when tiers 1 and 2 both 403'd; set `maxCharacters` high enough for the whole
post. An Apify `rag-web-browser` run is the other option, though it also failed on openai.com, so
prefer Exa where both are available.

**TIER 4: drive a real browser**, if the harness has one (an in-app preview browser, a Chrome
extension, or any headless browser you can script). Load the page and read the DOM directly. This is
also the reliable way to get `og:image` when the HTML never reaches you any other way:

```js
JSON.stringify([...document.querySelectorAll('meta[property^="og:"]')]
  .map(m => ({k: m.getAttribute('property'), v: m.content})))
```

**TIER 5: no article text obtained.** Same rule as video. Interactive run: ask the user to paste the
text. Unattended run: do NOT draft it, note the skip, and do NOT mark it processed, so it retries
once the block lifts.

Tiers 3 and 4 can be mixed: body text from a fetch tool, `og:image` from the browser. Record which
path worked in `source.json` under `ingestNote` so the next run does not rediscover it from scratch.

## Pasted text / generic link

Use the text directly as `content.text`. If there is no clear title or source, ask the user for a
title and where the CTA should point.

## source.json schema

```json
{
  "source": { "type": "youtube|article|text", "title": "", "url": "", "author": "", "siteName": "", "publishedDate": "" },
  "content": { "text": "", "segments": [] },
  "hero": { "type": "thumbnail|og-image|portrait|none", "localPath": "assets/hero.jpg", "url": "" },
  "cta": { "action": "Watch the full video|Read the full piece", "target": "@handle or URL" },
  "fetchedAt": "ISO8601"
}
```

Download the hero image into `assets/` so slides reference it locally. The CTA `action` flows into
the cover footer and the CTA slide.
