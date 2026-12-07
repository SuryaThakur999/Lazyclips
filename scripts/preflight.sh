#!/usr/bin/env bash
# preflight.sh URL -> prints licence/uploader/title/duration. Never decides for you.
# Commercial game footage is never auto-cleared: record WHY you may use a source before cutting.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: preflight.sh URL" >&2; exit 2; }
command -v yt-dlp >/dev/null || { echo "yt-dlp not installed (pip install yt-dlp)" >&2; exit 2; }
yt-dlp ${YTDLP_ARGS:-} --skip-download --print "license=%(license)s | uploader=%(uploader)s | title=%(title)s | duration=%(duration)s s" "$1" 2>&1 | grep -v -i deprecat
