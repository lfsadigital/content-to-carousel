#!/usr/bin/env bash
# Create an Instagram carousel DRAFT in Postiz from a finished content folder.
# NEVER publishes: uses `-t draft`. Postiz hosts the images itself (postiz upload),
# so no separate public image host is needed.
#
# Usage:  POSTIZ_API_KEY=... bash postiz-draft.sh <content-folder>
# Expects: <folder>/final-jpg/slide1.jpg .. slideN.jpg  and  <folder>/caption.md
set -euo pipefail

DIR="${1:-$PWD}"
cd "$DIR"
[ -n "${POSTIZ_API_KEY:-}" ] || { echo "ERROR: set POSTIZ_API_KEY first."; exit 1; }
command -v postiz >/dev/null || { echo "ERROR: postiz CLI not installed (npm i -g postiz)."; exit 1; }

# Find the connected Instagram integration id
IG=$(postiz integrations:list | jq -r '.[] | select(.identifier=="instagram") | .id' | head -1)
[ -n "$IG" ] && [ "$IG" != "null" ] || { echo "ERROR: no Instagram account connected in Postiz."; exit 1; }

# Upload each slide (max 10); collect the returned cdn.postiz.com URLs
urls=()
for f in final-jpg/slide*.jpg; do
  [ -e "$f" ] || continue
  u=$(postiz upload "$f" | jq -r '.path')
  [ -n "$u" ] && [ "$u" != "null" ] && urls+=("$u")
  [ "${#urls[@]}" -ge 10 ] && break
done
[ "${#urls[@]}" -ge 1 ] || { echo "ERROR: no slide JPEGs found in final-jpg/."; exit 1; }
media=$(IFS=,; echo "${urls[*]}")

# Pull the caption body and the first-comment hashtags out of caption.md
caption=$(awk '/^# Caption/{f=1;next} /^# First comment/{f=0} f' caption.md | sed '1{/^$/d}')
hashtags=$(awk '/^# First comment/{f=1;next} /^# Alt text/{f=0} f' caption.md | grep -m1 '^#' || true)

# Create the DRAFT (date is required by the API; drafts never publish regardless of it)
postiz posts:create -t draft \
  -c "$caption" -m "$media" \
  ${hashtags:+-c "$hashtags"} \
  --settings '{"post_type":"post"}' \
  -s "2030-01-01T12:00:00Z" \
  -i "$IG"

echo "Draft created in Postiz with ${#urls[@]} slides. It is a DRAFT and was NOT published."
