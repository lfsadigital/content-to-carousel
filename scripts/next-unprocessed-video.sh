#!/usr/bin/env bash
# Print the NEWEST channel video that is (a) not already processed, (b) not a known
# Short, and (c) longer than MIN seconds (default 180 = over 3 minutes, i.e. non-Short),
# as "NEW <id>|<title>|<url>". Prints "NONE" otherwise.
#
# Shorts are filtered by duration via yt-dlp. Once a video is confirmed a Short it is
# cached in skipped-shorts.txt so its duration is never re-fetched. Does NOT touch the
# processed-list (the caller appends only after a draft renders, so a video is never
# drafted twice and a failed run retries next time).
#
# Usage:  bash next-unprocessed-video.sh <channel_id> <processed-file> [min_seconds]
set -euo pipefail
CID="${1:?usage: next-unprocessed-video.sh <channel_id> <processed-file> [min_seconds]}"
DONE="${2:?usage: next-unprocessed-video.sh <channel_id> <processed-file> [min_seconds]}"
MIN="${3:-180}"
SKIP="$(dirname "$DONE")/skipped-shorts.txt"
touch "$DONE" "$SKIP"

# Candidate ids: in the feed (newest-first), not in processed, not in skipped-shorts cache.
mapfile -t cands < <(python3 - "$CID" "$DONE" "$SKIP" <<'PY'
import sys, re, urllib.request
cid, done, skip = sys.argv[1], sys.argv[2], sys.argv[3]
ua = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36"
xml = urllib.request.urlopen(urllib.request.Request(f"https://www.youtube.com/feeds/videos.xml?channel_id={cid}", headers={"User-Agent": ua}), timeout=30).read().decode("utf-8", "replace")
seen = set(open(done).read().split()) | set(open(skip).read().split())
for e in re.findall(r"<entry>.*?</entry>", xml, re.S):
    m = re.search(r"<yt:videoId>([^<]+)", e)
    if m and m.group(1) not in seen:
        print(m.group(1))
PY
)

for vid in "${cands[@]:-}"; do
  [ -n "$vid" ] || continue
  info=$(yt-dlp --skip-download --print "%(duration)s|%(title)s" "https://youtu.be/$vid" 2>/dev/null || true)
  dur="${info%%|*}"; title="${info#*|}"
  if [[ "$dur" =~ ^[0-9]+$ ]] && [ "$dur" -gt "$MIN" ]; then
    echo "NEW $vid|$title|https://youtu.be/$vid"
    exit 0
  elif [[ "$dur" =~ ^[0-9]+$ ]]; then
    echo "$vid" >> "$SKIP"   # confirmed Short -> cache so we never re-check it
  fi
  # if duration could not be read, leave it uncached so it retries next run
done
echo "NONE"
