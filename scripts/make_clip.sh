#!/usr/bin/env bash
# make_clip.sh SRC START_SEC DUR_SEC "CAPTION (\n = line break)" OUT.mp4
# Free tools only (ffmpeg). Output: 1080x1920, 30 fps, SAR 1:1, one static caption from frame 0,
# no crop / zoom / stretch ever, audio about -14 LUFS with true peak <= -3 dBFS measured after AAC.
#
# Layout is decided per source from its real aspect ratio (ffprobe), never by habit:
#   LAYOUT=auto   (default) source ~9:16 -> full-screen; anything else -> fit-width band over blurred fill
#   LAYOUT=full   force full-screen (only for sources that are already 9:16)
#   LAYOUT=band   force band (fit to width, aspect preserved, blurred extended background)
# Caption: CAP_STYLE=plain (white, black outline; default) | pill (white text on a solid dark pill)
# Env: FONT, FS (default 80, auto-shrinks so a line fits), TOPY (caption y, default 330), CAP_TOPY alias
set -euo pipefail
[ $# -eq 5 ] || { echo 'usage: make_clip.sh SRC START DUR "CAPTION" OUT.mp4' >&2; exit 2; }
SRC=$1; START=$2; DUR=$3; CAP=$4; OUT=$5
FONT=${FONT:-}
if [ -z "$FONT" ]; then
  for f in /usr/share/fonts/truetype/noto/NotoSans-Bold.ttf /usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf \
           /System/Library/Fonts/Supplemental/Arial\ Bold.ttf /Library/Fonts/Arial\ Bold.ttf C:/Windows/Fonts/arialbd.ttf; do
    [ -f "$f" ] && FONT=$f && break
  done
fi
[ -f "$FONT" ] || { echo "No bold font found. Set FONT=/path/to/bold.ttf" >&2; exit 2; }
FS=${FS:-80}; TOPY=${TOPY:-${CAP_TOPY:-330}}; CAP_STYLE=${CAP_STYLE:-plain}
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
printf '%b' "$CAP" > "$TMP/cap.txt"

# 1) Caption auto-fit: at FS 80 about 25 characters fit the 1080 px frame with margin. Shrink FS (min 56) for longer lines.
MAXLEN=$(awk '{ if (length($0)>m) m=length($0) } END { print m+0 }' "$TMP/cap.txt")
if [ "$MAXLEN" -gt 25 ]; then
  FS=$(( FS * 25 / MAXLEN )); [ "$FS" -lt 56 ] && FS=56
  [ "$MAXLEN" -gt $(( 25 * 80 / 56 )) ] && echo "WARN: caption line is $MAXLEN chars even at FS 56; shorten it (hook lines are 3-8 words)." >&2
  echo "caption auto-fit: longest line $MAXLEN chars -> FS $FS" >&2
fi

# 2) Probe the source and pick the layout
IFS=, read SW SH < <(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0 "$SRC")
LAYOUT=${LAYOUT:-auto}
if [ "$LAYOUT" = auto ]; then
  # 9:16 = 0.5625. Treat 0.54..0.58 as natively vertical.
  if awk -v w="$SW" -v h="$SH" 'BEGIN{r=w/h; exit !(r>=0.54 && r<=0.58)}'; then LAYOUT=full; else LAYOUT=band; fi
fi
echo "source ${SW}x${SH} -> layout $LAYOUT" >&2

# 3) Two-pass loudnorm (single pass undershoots)
M=$(ffmpeg -hide_banner -nostats -ss "$START" -t "$DUR" -i "$SRC" -vn -af loudnorm=I=-14:TP=-3:LRA=11:print_format=json -f null - 2>&1 | sed -n '/^{/,/^}/p')
g(){ echo "$M" | grep "\"$1\"" | sed 's/.*: "\(.*\)".*/\1/'; }
HAS_AUDIO=$(ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "$SRC" | head -1)
if [ -n "$HAS_AUDIO" ]; then
  LN="loudnorm=I=-14:TP=-3:LRA=11:measured_I=$(g input_i):measured_TP=$(g input_tp):measured_LRA=$(g input_lra):measured_thresh=$(g input_thresh):offset=$(g target_offset):linear=true,aresample=48000"
  AOPT=(-af "$LN" -c:a aac -b:a 192k)
else
  echo "WARN: source has no audio track" >&2; AOPT=(-an)
fi

ALIGN=""; ffmpeg -hide_banner -h filter=drawtext 2>&1 | grep -q text_align && ALIGN=":text_align=center"
# 4) Caption filter. Pill = drawtext with a solid box.
if [ "$CAP_STYLE" = pill ]; then
  CAPF="drawtext=fontfile=$FONT:textfile=$TMP/cap.txt:fontsize=$FS:fontcolor=white:box=1:boxcolor=black@0.85:boxborderw=28:line_spacing=12$ALIGN:x=(w-text_w)/2:y=$TOPY"
else
  CAPF="drawtext=fontfile=$FONT:textfile=$TMP/cap.txt:fontsize=$FS:fontcolor=white:borderw=4:bordercolor=black:line_spacing=12$ALIGN:x=(w-text_w)/2:y=$TOPY"
fi

ENC=(-c:v libx264 -preset medium -b:v 10M -minrate 10M -maxrate 12M -bufsize 18M -movflags +faststart)
if [ "$LAYOUT" = band ]; then
  # fit to width (aspect preserved), blurred copy fills the rest. Nothing is cropped from the foreground.
  FC="[0:v]split[a][b];[a]scale=1080:-2:flags=lanczos[fg];[b]scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,gblur=sigma=30[bg];[bg][fg]overlay=0:(H-h)/2,$CAPF,fps=30,setsar=1,format=yuv420p[v]"
  ffmpeg -v error -y -ss "$START" -t "$DUR" -i "$SRC" -filter_complex "$FC" -map "[v]" -map 0:a? "${ENC[@]}" "${AOPT[@]}" "$TMP/pass1.mp4"
else
  # natively vertical: fit inside 1080x1920 (decrease + pad, so no crop even if slightly off 9:16)
  VF="scale=1080:1920:force_original_aspect_ratio=decrease:flags=lanczos,pad=1080:1920:(ow-iw)/2:(oh-ih)/2:black,$CAPF,fps=30,setsar=1,format=yuv420p"
  ffmpeg -v error -y -ss "$START" -t "$DUR" -i "$SRC" -vf "$VF" -map 0:v:0 -map 0:a? "${ENC[@]}" "${AOPT[@]}" "$TMP/pass1.mp4"
fi

# 5) True-peak step: AAC overshoots, so run a fast limiter on audio only, video stream copied.
if [ -n "$HAS_AUDIO" ]; then
  ffmpeg -v error -y -i "$TMP/pass1.mp4" -c:v copy -af "alimiter=limit=0.61:attack=1:release=20:level=false" -c:a aac -b:a 192k -movflags +faststart "$OUT"
else
  cp "$TMP/pass1.mp4" "$OUT"
fi
echo "layout=$LAYOUT" > "${OUT%.mp4}.layout"
echo "wrote $OUT  (next: scripts/verify_clip.sh $OUT, scripts/frame_gate.py $OUT, scripts/sync_check.sh $OUT --approve)"
