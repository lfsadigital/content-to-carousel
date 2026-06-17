#!/usr/bin/env bash
# Render every slideN.html in TARGET dir (default: current dir) to out/slideN.png
# at native 1080x1350 using a headless Chrome/Chromium found on this machine.
# Usage:  bash render.sh [target_dir]
#   Override the browser with:  CHROME=/path/to/chrome bash render.sh [dir]
set -e
DIR="${1:-$PWD}"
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
[ -n "${CHROME:-}" ] || { echo "Chrome/Chromium not found. Install Google Chrome, or set CHROME=/path/to/chrome"; exit 1; }

W=1080; H=1350
mkdir -p out
shopt -s nullglob
for f in slide*.html; do
  n="${f%.html}"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --no-sandbox \
    --force-device-scale-factor=1 --default-background-color=00000000 \
    --window-size=$W,$H --virtual-time-budget=4000 \
    --screenshot="out/$n.png" --allow-file-access-from-files \
    "file://$DIR/$f" >/dev/null 2>&1
  sz=$(wc -c < "out/$n.png" 2>/dev/null || echo 0)
  if [ "${sz:-0}" -lt 5000 ]; then
    echo "WARNING: out/$n.png is only ${sz} bytes - likely a broken render (missing asset or CSS 404). Open $f and read the PNG."
  else
    echo "rendered out/$n.png (${sz} bytes)"
  fi
done
echo "done -> $DIR/out/"
