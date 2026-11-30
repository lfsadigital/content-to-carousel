#!/usr/bin/env bash
# Turn an approved, rendered carousel into a vertical Reel / Short / TikTok.
#
# Reads the slides render.sh already made (out/slideN.png, 1080x1350) and writes:
#   reel/reel.mp4        1080x1920, 30fps, H.264 + AAC (silent track unless --music)
#   reel/reel-cover.jpg  the cover frame, for the Reels cover picker
#
# Each slide sits centred on its own background colour (sampled from the slide's
# top-left corner, so light and dark slides both extend seamlessly to 9:16), with a slow push-in, a swipe-style transition to the
# next slide, and a thin progress bar. Slide time is set from how many words the
# slide has, so dense slides stay up long enough to read.
#
# Usage:
#   bash reel.sh <carousel_dir> [--music track.mp3] [--seconds N] [--accent "#F5C518"]
#                               [--transition slideleft|fade|none] [--no-bar]
#
#   --music       optional audio bed (faded in/out, trimmed to the video). Most
#                 people add trending audio in the Instagram app instead.
#   --seconds     fixed seconds per slide instead of the word-count timing.
#   --accent      progress-bar colour (default: white).
#   --transition  default slideleft (feels like a swipe).
#
# Needs: ffmpeg 4.3+ (brew install ffmpeg / apt install ffmpeg / winget install ffmpeg)
# Env:   FFMPEG=/path/to/ffmpeg  FFPROBE=/path/to/ffprobe
set -euo pipefail

die() { echo "FAIL: $*" >&2; exit 1; }

RAW=""; MUSIC=""; FIXED=""; ACCENT="#FFFFFF"; TRANS="slideleft"; BAR=1
while [ $# -gt 0 ]; do
  case "$1" in
    --music) MUSIC="${2:-}"; shift 2 ;;
    --seconds) FIXED="${2:-}"; shift 2 ;;
    --accent) ACCENT="${2:-}"; shift 2 ;;
    --transition) TRANS="${2:-}"; shift 2 ;;
    --no-bar) BAR=0; shift ;;
    -h|--help) sed -n '2,27p' "$0"; exit 0 ;;
    -*) die "unknown option $1" ;;
    *) RAW="$1"; shift ;;
  esac
done

DIR="$(cd "${RAW:-$PWD}" 2>/dev/null && pwd)" || die "carousel dir not found: ${RAW:-$PWD}"
FFMPEG="${FFMPEG:-$(command -v ffmpeg || true)}"
FFPROBE="${FFPROBE:-$(command -v ffprobe || true)}"
[ -n "$FFMPEG" ] || die "ffmpeg not found. Install it (brew install ffmpeg) or set FFMPEG=/path/to/ffmpeg"
[ -z "$MUSIC" ] || [ -r "$MUSIC" ] || die "music file not readable: $MUSIC"
case "$TRANS" in slideleft|fade|none) ;; *) die "--transition must be slideleft, fade or none" ;; esac
ACCENT="${ACCENT#\#}"; [[ "$ACCENT" =~ ^[0-9A-Fa-f]{6}$ ]] || die "--accent must be a hex colour like #F5C518"

# Slides in numeric order (slide2 before slide10).
SLIDES=()
while IFS= read -r f; do SLIDES+=("$f"); done < <(
  ls "$DIR"/out/slide*.png 2>/dev/null | awk -F'slide' '{n=$NF; sub(/\.png$/,"",n); print n"\t"$0}' \
    | sort -n | cut -f2-)
N=${#SLIDES[@]}
[ "$N" -ge 2 ] || die "need at least 2 rendered slides in $DIR/out/ (run render.sh first)"

# Seconds per slide: cover 3.0s, CTA 3.0s, middle slides 2.2s + 0.08s per word, 2.5s to 5s.
words_in() {
  local html="${1%.png}"; html="$DIR/$(basename "$html").html"
  [ -r "$html" ] || { echo 0; return; }
  perl -0777 -ne 's/<(style|script)\b.*?<\/\1>//gis; s/<[^>]+>/ /g; s/&[a-z#0-9]+;/ /gi; my @w = /\S+/g; print scalar @w' "$html" 2>/dev/null || echo 0
}
T=0.45; [ "$TRANS" = none ] && T=0
DUR=()
for i in "${!SLIDES[@]}"; do
  if [ -n "$FIXED" ]; then d="$FIXED"
  elif [ "$i" -eq 0 ] || [ "$i" -eq $((N-1)) ]; then d=3.0
  else d=$(awk -v w="$(words_in "${SLIDES[$i]}")" 'BEGIN{d=2.2+0.08*w; if(d<2.5)d=2.5; if(d>5)d=5; printf "%.2f", d}')
  fi
  DUR+=("$d")
done

TOTAL=$(printf '%s\n' "${DUR[@]}" | awk -v n="$N" -v t="$T" '{s+=$1} END{printf "%.3f", s-(n-1)*t}')
mkdir -p "$DIR/reel"
OUT="$DIR/reel/reel.mp4"

# ---- build the filter graph ------------------------------------------------
INPUTS=(); FG=""
for i in "${!SLIDES[@]}"; do
  d=${DUR[$i]}
  INPUTS+=(-loop 1 -framerate 30 -t "$d" -i "${SLIDES[$i]}")
  frames=$(awk -v d="$d" 'BEGIN{printf "%d", d*30}')
  FG+="[$i:v]scale=1080:1350,setsar=1,split=2[a$i][b$i];"
  FG+="[a$i]crop=2:2:3:3,scale=1080:1920:flags=neighbor[bg$i];"
  FG+="[bg$i][b$i]overlay=0:285,format=yuv420p,scale=2160:3840,"
  FG+="zoompan=z='1+0.035*on/$frames':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=1:s=1080x1920:fps=30,setpts=PTS-STARTPTS,fps=30,trim=duration=$d[s$i];"
done

if [ "$TRANS" = none ]; then
  for i in "${!SLIDES[@]}"; do FG+="[s$i]"; done
  FG+="concat=n=$N:v=1:a=0[v0];"
else
  prev="s0"; acc=0
  for ((i=1; i<N; i++)); do
    acc=$(awk -v a="$acc" -v d="${DUR[$((i-1))]}" -v t="$T" 'BEGIN{printf "%.3f", a+d-t}')
    lab="x$i"; [ "$i" -eq $((N-1)) ] && lab="v0"
    FG+="[$prev][s$i]xfade=transition=$TRANS:duration=$T:offset=$acc[$lab];"
    prev="$lab"
  done
fi

if [ "$BAR" -eq 1 ]; then
  FG+="color=c=0x$ACCENT@0.9:s=1080x8:r=30:d=$TOTAL[bar];"
  FG+="color=c=0xFFFFFF@0.18:s=1080x8:r=30:d=$TOTAL[track];"
  FG+="[v0][track]overlay=0:1664[v1];[v1][bar]overlay=x='-w+w*t/$TOTAL':y=1664:shortest=1,format=yuv420p[v];"
else
  FG+="[v0]format=yuv420p[v];"
fi

# ---- audio: music bed or a silent track (some platforms reject no-audio files)
if [ -n "$MUSIC" ]; then
  AUDIO_IN=(-i "$MUSIC"); AIDX=$N
  FADE_OUT=$(awk -v t="$TOTAL" 'BEGIN{printf "%.3f", t-1.5}')
  AF="[$AIDX:a]atrim=0:$TOTAL,asetpts=PTS-STARTPTS,afade=t=in:d=0.8,afade=t=out:st=$FADE_OUT:d=1.5,volume=0.8[a]"
else
  AUDIO_IN=(-f lavfi -t "$TOTAL" -i anullsrc=r=48000:cl=stereo); AIDX=$N
  AF="[$AIDX:a]anull[a]"
fi

echo "reel: $N slides, ${TOTAL}s, transition=$TRANS -> $OUT"
"$FFMPEG" -hide_banner -loglevel error -y "${INPUTS[@]}" "${AUDIO_IN[@]}" \
  -filter_complex "${FG}${AF}" -map "[v]" -map "[a]" \
  -c:v libx264 -profile:v high -preset medium -crf 18 -pix_fmt yuv420p -r 30 \
  -c:a aac -b:a 192k -t "$TOTAL" -movflags +faststart "$OUT" \
  || die "ffmpeg failed while building the reel"

# Cover frame for the Reels cover picker (slide 1, settled, no motion blur).
"$FFMPEG" -hide_banner -loglevel error -y -ss 1.0 -i "$OUT" -frames:v 1 -q:v 2 "$DIR/reel/reel-cover.jpg" \
  || die "could not extract the cover frame"

# ---- verify, never report success for a bad file ---------------------------
[ -s "$OUT" ] || die "no reel written"
if [ -n "$FFPROBE" ]; then
  dims=$("$FFPROBE" -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0:s=x "$OUT")
  got=$("$FFPROBE" -v error -show_entries format=duration -of default=nw=1:nk=1 "$OUT")
  [ "$dims" = "1080x1920" ] || die "reel is $dims, expected 1080x1920"
  awk -v g="$got" -v t="$TOTAL" 'BEGIN{exit !(g > t-0.5 && g < t+0.5)}' || die "reel is ${got}s, expected ~${TOTAL}s"
  echo "verified: $dims, ${got}s"
fi
echo "done -> $OUT"
echo "        $DIR/reel/reel-cover.jpg"
