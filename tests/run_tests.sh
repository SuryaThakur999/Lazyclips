#!/usr/bin/env bash
# End-to-end self-test on generated video. Positive cases must pass, negative cases must fail.
set -uo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); S=$R/scripts; T=$(mktemp -d); cd "$T"; pass=0; failn=0
ok(){ if "$@" >/dev/null 2>&1; then pass=$((pass+1)); echo "ok   $*"; else failn=$((failn+1)); echo "FAIL $*"; fi; }
no(){ if "$@" >/dev/null 2>&1; then failn=$((failn+1)); echo "FAIL (should fail) $*"; else pass=$((pass+1)); echo "ok   (fails as expected) $*"; fi; }
mk(){ ffmpeg -v error -y -f lavfi -i "testsrc2=size=$1:rate=30:duration=20" -f lavfi -i "sine=frequency=440:duration=20" -c:v libx264 -preset ultrafast -c:a aac -shortest "$2"; }
mk 1920x1080 wide.mp4; mk 1080x1920 vert.mp4; mk 1920x960 two1.mp4
ok $S/make_clip.sh wide.mp4 1 18 "Nobody parks like this" w.mp4
ok $S/verify_clip.sh w.mp4 w.jpg
ok $S/frame_gate.py w.mp4
ok $S/sync_check.sh w.mp4 --approve
ok $S/sync_check.sh w.mp4 --shipped
ok $S/make_clip.sh vert.mp4 0 16 "Short caption here" v.mp4
ok $S/verify_clip.sh v.mp4 v.jpg
ok $S/make_clip.sh two1.mp4 0 16 "Two to one source" t.mp4
ok $S/verify_clip.sh t.mp4 t.jpg
ok $S/thumbnail.sh w.mp4 5 "Hook text here" th.jpg
ok python3 $S/caption_lint.py "the pillar didn't move"
no python3 $S/caption_lint.py "You won't believe this insane crash #gta6"
no python3 $S/caption_lint.py "the pillar didn't move" --source-text "the pillar didn't move"
# negatives
ffmpeg -v error -y -i w.mp4 -vf "scale=1080:1920,setsar=60/19" -t 10 -c:a copy bad.mp4
no $S/verify_clip.sh bad.mp4 bad.jpg
ffmpeg -v error -y -i w.mp4 -vf "loop=loop=8:size=1:start=100" -c:a copy frozen.mp4
no $S/frame_gate.py frozen.mp4
ffmpeg -v error -y -i w.mp4 -c copy -t 17 w.mp4.tmp.mp4 && mv w.mp4.tmp.mp4 w.mp4
no $S/sync_check.sh w.mp4 --shipped
printf '2026-12-21T13:00\n' > ex.csv
ok python3 $S/schedule_grid.py --start 2026-12-21 --tz UTC --existing ex.csv --count 9 --per-day 5
no python3 $S/schedule_grid.py --start 2026-12-21 --tz UTC --count 9 --per-day 5 --days 1
echo "passed $pass, failed $failn"; rm -rf "$T"; [ $failn -eq 0 ]
