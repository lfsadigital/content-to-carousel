#!/usr/bin/env bash
# Render every slideN.html in TARGET dir (default: current dir) to out/slideN.png
# at native 1080x1350 using a headless Chrome/Chromium found on this machine.
#
# Usage:  bash render.sh [target_dir]
#   target_dir may be RELATIVE (to your current shell dir) or ABSOLUTE -- both
#   work; it is resolved to an absolute path before use.
#     bash render.sh                              # current directory
#     bash render.sh carousels/2026-06-15-my-post # relative
#     bash render.sh /full/path/to/2026-06-15-my-post
#
# Fails LOUDLY (non-zero exit, "FAIL:" lines) rather than producing bad slides
# quietly. A relative target dir used to build a malformed "file://dir/x.html"
# URL; Chrome rejects that with ERR_INVALID_URL, renders its own "This site
# can't be reached" page, screenshots THAT -- and still exits 0, so every slide
# looked like it had rendered. This script now verifies each PNG before it
# reports success.
#
# Env overrides:  CHROME=/path/to/chrome   MIN_PNG_BYTES=20000
set -euo pipefail

# --- resolve target to an ABSOLUTE path (relative input is fine) -------------
RAW="${1:-$PWD}"
DIR="$(cd "$RAW" 2>/dev/null && pwd)" || {
  echo "FAIL: target dir not found: $RAW" >&2
  exit 1
}
cd "$DIR"

# Locate a Chrome/Chromium binary across macOS / Linux / Windows (Git Bash).
if [ -z "${CHROME:-}" ]; then
  for c in \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium" \
    "$(command -v google-chrome 2>/dev/null || true)" \
    "$(command -v google-chrome-stable 2>/dev/null || true)" \
    "$(command -v chromium 2>/dev/null || true)" \
    "$(command -v chromium-browser 2>/dev/null || true)" \
    "/c/Program Files/Google/Chrome/Application/chrome.exe" \
    "/c/Program Files (x86)/Google/Chrome/Application/chrome.exe"; do
    if [ -n "$c" ] && [ -x "$c" ]; then CHROME="$c"; break; fi
  done
fi
[ -n "${CHROME:-}" ] || { echo "FAIL: Chrome/Chromium not found. Install Google Chrome, or set CHROME=/path/to/chrome" >&2; exit 1; }

W=1080; H=1350
MIN_PNG_BYTES="${MIN_PNG_BYTES:-20000}"
mkdir -p out
shopt -s nullglob

DOM="$(mktemp)"; trap 'rm -f "$DOM"' EXIT

# Read PNG pixel dimensions straight out of the IHDR header (no deps, portable).
png_dims() {
  od -An -tu1 -j16 -N8 "$1" | tr -s ' \n' ' ' \
    | awk '{print ($1*16777216+$2*65536+$3*256+$4)"x"($5*16777216+$6*65536+$7*256+$8)}'
}

rendered=0; failed=0

for f in slide*.html; do
  n="${f%.html}"
  url="file://$DIR/$f"

  # Guard 1 (pre-flight): a valid local file URL is file:/// + absolute path.
  # A relative $DIR yields file://somedir/... which Chrome rejects outright.
  case "$url" in
    file:///*) ;;
    *) echo "FAIL: refusing to render $f -- malformed file URL: $url" >&2; exit 1 ;;
  esac
  [ -r "$f" ] || { echo "FAIL: cannot read $DIR/$f" >&2; exit 1; }

  rm -f "out/$n.png"
  # --dump-dom rides along on the same navigation, so verifying what Chrome
  # actually loaded costs no extra render.
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --no-sandbox \
    --force-device-scale-factor=1 --default-background-color=00000000 \
    --window-size=$W,$H --virtual-time-budget=4000 \
    --screenshot="out/$n.png" --dump-dom --allow-file-access-from-files \
    "$url" >"$DOM" 2>/dev/null || true

  # Guard 2: the PNG has to exist at all (Chrome exits 0 even when it fails).
  if [ ! -f "out/$n.png" ]; then
    echo "FAIL: $n -- Chrome wrote no PNG for $url" >&2
    failed=$((failed + 1)); continue
  fi

  # Guard 3: the loaded document must not be a Chrome error page. A size check
  # alone will NOT catch this -- the error page weighs ~28KB, more than a plain
  # "too small" floor would reject.
  if grep -q 'id="main-frame-error"' "$DOM"; then
    code="$(grep -o 'ERR_[A-Z_]\{3,\}' "$DOM" | head -1 || true)"
    echo "FAIL: $n -- Chrome rendered its own error page (${code:-network error}) for $url" >&2
    echo "      The PNG is a screenshot of that error, not your slide." >&2
    failed=$((failed + 1)); continue
  fi

  sz="$(wc -c < "out/$n.png" | tr -d ' ')"
  dims="$(png_dims "out/$n.png")"

  # Guard 4: suspiciously small PNG = blank page, missing CSS, or dead assets.
  if [ "${sz:-0}" -lt "$MIN_PNG_BYTES" ]; then
    echo "FAIL: $n -- PNG is only ${sz} bytes (floor ${MIN_PNG_BYTES}); likely a blank slide, missing CSS, or 404'd asset." >&2
    failed=$((failed + 1)); continue
  fi

  # Guard 5: wrong canvas size means the slide's own layout is broken.
  if [ "$dims" != "${W}x${H}" ]; then
    echo "FAIL: $n -- PNG is ${dims}, expected ${W}x${H}." >&2
    failed=$((failed + 1)); continue
  fi

  echo "rendered out/$n.png (${sz} bytes, ${dims})"
  rendered=$((rendered + 1))
done

if [ "$rendered" -eq 0 ] && [ "$failed" -eq 0 ]; then
  echo "FAIL: no slide*.html files found in $DIR" >&2
  exit 1
fi

if [ "$failed" -gt 0 ]; then
  echo "FAIL: ${failed} slide(s) did not render correctly -- see above. Nothing here is publishable." >&2
  exit 1
fi

echo "done -> $DIR/out/  (${rendered} slides, all verified)"
