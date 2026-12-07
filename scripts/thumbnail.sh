#!/usr/bin/env bash
# thumbnail.sh MASTER.mp4 TIME_SEC "HOOK TEXT" OUT.jpg
# Real frame from the approved master (no crop, no stretch, no blur) + optional logo + hook text. 1080x1920 JPEG.
# Approved recipe (owner-approved, see skills/clip-thumbnails): logo in the middle raised ~10% of frame height
# (centre y ~770), hook text below it (~y1150), white bold with black outline, 3-5 words, above y1496
# (TikTok's cover crops the bottom). The hook must differ from the post title and from the burned caption.
# Env: LOGO=/path/logo.png (you supply it; trademarked logos are not shipped), LOGO_W=480, LOGO_CY=770, TEXT_Y=1150, FS=92, FONT
# Never place text/logo over a facecam, a face, or baked source text: move it with LOGO_CY / TEXT_Y.
set -euo pipefail
[ $# -eq 4 ] || { echo 'usage: thumbnail.sh MASTER.mp4 TIME "HOOK" OUT.jpg' >&2; exit 2; }
M=$1; T=$2; HOOK=$3; OUT=$4
FONT=${FONT:-}; for f in /usr/share/fonts/truetype/noto/NotoSans-Black.ttf /usr/share/fonts/truetype/noto/NotoSans-Bold.ttf /usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf; do [ -z "$FONT" ] && [ -f "$f" ] && FONT=$f; done
[ -f "$FONT" ] || { echo "Set FONT=/path/bold.ttf" >&2; exit 2; }
FS=${FS:-92}; TEXT_Y=${TEXT_Y:-1150}; LOGO_W=${LOGO_W:-480}; LOGO_CY=${LOGO_CY:-770}
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT; printf '%b' "$HOOK" > "$TMP/h.txt"
N=$(awk '{ if (length($0)>m) m=length($0) } END{print m+0}' "$TMP/h.txt"); [ "$N" -gt 18 ] && FS=$(( FS * 18 / N )) && echo "hook auto-fit FS=$FS" >&2
ALIGN=""; ffmpeg -hide_banner -h filter=drawtext 2>&1 | grep -q text_align && ALIGN=":text_align=center"
TXT="drawtext=fontfile=$FONT:textfile=$TMP/h.txt:fontsize=$FS:fontcolor=white:borderw=4:bordercolor=black:line_spacing=10$ALIGN:x=(w-text_w)/2:y=$TEXT_Y"
if [ -n "${LOGO:-}" ]; then
  ffmpeg -v error -y -ss "$T" -i "$M" -i "$LOGO" -filter_complex "[1:v]scale=$LOGO_W:-1[l];[0:v]scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2,setsar=1[b];[b][l]overlay=(W-w)/2:$LOGO_CY-h/2,$TXT" -frames:v 1 -q:v 2 "$OUT"
else
  ffmpeg -v error -y -ss "$T" -i "$M" -vf "scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2,setsar=1,$TXT" -frames:v 1 -q:v 2 "$OUT"
fi
echo "wrote $OUT. Owner approval is required before it is used (send it as a strip with the others)."
