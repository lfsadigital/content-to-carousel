#!/usr/bin/env bash
# Detection helper for the trigger routine. Checks a YouTube channel's free RSS feed
# for the latest upload and compares it to the last one we processed (a state file).
# Prints "NEW <id>|<title>|<url>" if there is a new video, else "NONE".
# Does NOT update the state file - the caller updates it only after a draft succeeds,
# so a failed run retries next time instead of silently skipping the video.
#
# Usage:  bash check-new-video.sh <channel_id> <state-file>
set -euo pipefail

CID="${1:?usage: check-new-video.sh <channel_id> <state-file>}"
STATE="${2:?usage: check-new-video.sh <channel_id> <state-file>}"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36"

feed=$(curl -sL -A "$UA" "https://www.youtube.com/feeds/videos.xml?channel_id=$CID")
vid=$(printf '%s' "$feed" | grep -oE '<yt:videoId>[^<]+' | head -1 | sed 's/<yt:videoId>//')
title=$(printf '%s' "$feed" | grep -oE '<title>[^<]+' | sed -n '2p' | sed 's/<title>//')
last=$(cat "$STATE" 2>/dev/null || echo "")

if [ -n "$vid" ] && [ "$vid" != "$last" ]; then
  echo "NEW $vid|$title|https://youtu.be/$vid"
else
  echo "NONE"
fi
