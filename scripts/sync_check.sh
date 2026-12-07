#!/usr/bin/env bash
# sync_check.sh FILE.mp4 --approve            record the QA'd file's SHA-256 + A/V timing in FILE.mp4.qa.json
# sync_check.sh FILE.mp4 --shipped            before upload: confirm the bytes about to ship are the bytes that passed QA
# "QA on shipped bytes": QA is only valid for the exact file that gets uploaded. Any re-encode, re-mux or
# "small fix" after QA voids it. Also checks audio/video stream start offset and duration gap (A/V sync drift).
# Env: MAX_SYNC_MS (default 40). This detects container/stream drift, not lip-sync by ear: listen once.
set -euo pipefail
[ $# -eq 2 ] || { echo "usage: sync_check.sh FILE.mp4 --approve|--shipped" >&2; exit 2; }
F=$1; MODE=$2; Q="$F.qa.json"; MAX=${MAX_SYNC_MS:-40}
SHA=$(sha256sum "$F" | cut -d' ' -f1)
J=$(ffprobe -v error -show_entries stream=codec_type,start_time,duration -of json "$F")
python3 - "$J" "$SHA" "$MODE" "$Q" "$MAX" <<'PY'
import json, sys, os
j = json.loads(sys.argv[1]); sha, mode, q, mx = sys.argv[2], sys.argv[3], sys.argv[4], float(sys.argv[5])
v = next(s for s in j["streams"] if s["codec_type"] == "video")
a = next((s for s in j["streams"] if s["codec_type"] == "audio"), None)
rec = {"sha256": sha}
bad = []
if a:
    off = abs(float(a["start_time"]) - float(v["start_time"])) * 1000
    gap = abs(float(a["duration"]) - float(v["duration"])) * 1000
    rec.update(start_offset_ms=round(off, 1), duration_gap_ms=round(gap, 1))
    if off > mx: bad.append(f"audio/video start offset {off:.0f} ms > {mx:.0f}")
    if gap > 3 * mx: bad.append(f"audio/video duration gap {gap:.0f} ms > {3*mx:.0f}")
    print(f"start offset {off:.1f} ms, duration gap {gap:.1f} ms")
else: print("no audio stream")
if mode == "--approve":
    if bad: print("SYNC FAIL:", "; ".join(bad)); sys.exit(1)
    json.dump(rec, open(q, "w"), indent=1); print("approved:", sha[:16], "->", q)
elif mode == "--shipped":
    if not os.path.exists(q): print("NO QA RECORD: this file never passed QA. Do not ship."); sys.exit(1)
    old = json.load(open(q))["sha256"]
    if old != sha: print(f"BYTES CHANGED since QA ({old[:12]} -> {sha[:12]}). QA is void. Re-run the whole QA chain."); sys.exit(1)
    if bad: print("SYNC FAIL:", "; ".join(bad)); sys.exit(1)
    print("SHIPPED BYTES MATCH the QA'd file. OK to upload.")
else: sys.exit(2)
PY
