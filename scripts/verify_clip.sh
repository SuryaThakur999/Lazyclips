#!/usr/bin/env bash
# verify_clip.sh CLIP.mp4 [SHEET.jpg]
# HARD GATES (exit 1): geometry exactly 1080x1920 SAR 1:1, bitrate >= 8 Mbps, duration >= 15 s (MIN_DUR),
# true peak <= -3.0 dBFS measured on the final file. Also prints scene cuts, loudness and writes a contact sheet.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: verify_clip.sh CLIP.mp4 [SHEET.jpg]" >&2; exit 2; }
C=$1; S=${2:-${C%.mp4}_sheet.jpg}; MIN_DUR=${MIN_DUR:-15}
fail=0
IFS=, read W H SAR DAR < <(ffprobe -v error -select_streams v:0 -show_entries stream=width,height,sample_aspect_ratio,display_aspect_ratio -of csv=p=0 "$C")
if [ "$W" != 1080 ] || [ "$H" != 1920 ] || [ "$SAR" != "1:1" ]; then echo "QA FAIL geometry: ${W}x${H} SAR $SAR DAR $DAR (need 1080x1920 SAR 1:1). Re-export ending the filter chain with setsar=1." >&2; fail=1
else echo "QA PASS geometry 1080x1920 SAR 1:1 DAR $DAR"; fi
BR=$(ffprobe -v error -show_entries format=bit_rate -of csv=p=0 "$C"); D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$C")
if [ "${BR:-0}" -lt 8000000 ]; then echo "QA FAIL bitrate $BR < 8 Mbps" >&2; fail=1; else echo "QA PASS bitrate $BR"; fi
if awk -v d="$D" -v m="$MIN_DUR" 'BEGIN{exit !(d<m)}'; then echo "QA FAIL duration ${D}s < ${MIN_DUR}s. Flag it, do not pad." >&2; fail=1; else echo "QA PASS duration ${D}s"; fi
# scene cuts: whole frame for full-screen layout, picture band only for band layout (bars dilute the score)
LAYOUT=band; [ -f "${C%.mp4}.layout" ] && LAYOUT=$(sed -n 's/^layout=//p' "${C%.mp4}.layout")
if [ "$LAYOUT" = full ]; then BAND=${BAND:-null}; else BAND=${BAND:-crop=1080:600:0:660}; fi
echo "layout=$LAYOUT; scene cuts (thr 0.2), seconds:"
ffmpeg -hide_banner -i "$C" -vf "$BAND,select='gt(scene,0.2)',metadata=print:file=-" -an -f null - 2>&1 | grep pts_time | sed 's/.*pts_time://' | tr '\n' ' ' || true; echo
if ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "$C" | grep -q .; then
  L=$(ffmpeg -hide_banner -nostats -i "$C" -af ebur128=peak=true -f null - 2>&1 | grep -A14 Summary || true)
  echo "$L" | grep -E "I:|LRA:|Peak:" || true
  TP=$(ffmpeg -hide_banner -nostats -i "$C" -af loudnorm=print_format=json -f null - 2>&1 | sed -n '/^{/,/^}/p' | grep '"input_tp"' | sed 's/.*: "\(.*\)".*/\1/')
  LU=$(ffmpeg -hide_banner -nostats -i "$C" -af loudnorm=print_format=json -f null - 2>&1 | sed -n '/^{/,/^}/p' | grep '"input_i"' | sed 's/.*: "\(.*\)".*/\1/')
  echo "measured on final file: integrated ${LU} LUFS, true peak ${TP} dBTP"
  if awk -v t="$TP" 'BEGIN{exit !(t>-3.0)}'; then echo "QA FAIL true peak $TP > -3.0 dBTP. Run the alimiter reburn (see skills/clip-edit)." >&2; fail=1; else echo "QA PASS true peak $TP"; fi
else echo "WARN: no audio track"; fi
ffmpeg -v error -y -i "$C" -filter_complex "[0:v]split[a][b];[a]trim=0:3,fps=4,scale=270:-1[h];[b]trim=3:$D,setpts=PTS-STARTPTS,fps=1,scale=270:-1[r];[h][r]concat=n=2:v=1,tile=6x4" -frames:v 1 "$S" && echo "sheet: $S (first 3 s at 4 fps, then 1 fps). LOOK AT IT."
[ $fail -eq 0 ] && echo "verify_clip: PASS" || { echo "verify_clip: FAIL" >&2; exit 1; }
