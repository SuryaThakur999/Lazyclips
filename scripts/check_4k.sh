#!/usr/bin/env bash
# check_4k.sh URL -> exit 0 if a 2160p+ video format exists, 1 if not, 3 if the check could not run.
# This is the scout's pre-verification gate (rule: no lead reaches a producer without it).
# Metadata only, nothing is downloaded. If the site blocks yt-dlp (bot check), fall back to the
# browser method in skills/clip-scout/SKILL.md (open the video, read the player's quality menu).
# Env: YTDLP_ARGS (e.g. "--cookies-from-browser firefox")
set -uo pipefail
[ $# -ge 1 ] || { echo "usage: check_4k.sh URL" >&2; exit 2; }
command -v yt-dlp >/dev/null || { echo "UNKNOWN: yt-dlp not installed" >&2; exit 3; }
OUT=$(yt-dlp ${YTDLP_ARGS:-} --skip-download --no-warnings -J "$1" 2>/tmp/check4k.err | python3 -c '
import sys, json
try:
    d = json.load(sys.stdin) or {}
except Exception:
    print("ERR"); sys.exit(0)
if not d.get("formats"):
    print("ERR"); sys.exit(0)
hs = sorted({f.get("height") for f in d.get("formats", []) if f.get("vcodec") not in (None, "none") and f.get("height")})
print(max(hs) if hs else 0)
')
if [ "$OUT" = "ERR" ] || [ -z "$OUT" ]; then echo "UNKNOWN: could not read formats ($(grep -v -i deprecat /tmp/check4k.err | head -c 200 | tr '\n' ' '))"; exit 3; fi
if [ "$OUT" -ge 2160 ]; then echo "PASS: max height ${OUT}p"; exit 0; fi
echo "FAIL: max height ${OUT}p (< 2160). Kill this lead."; exit 1
