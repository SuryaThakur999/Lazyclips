---
name: clip-qa
description: Gate every finished cut before it is shown or scheduled: geometry, bitrate, length, true peak, frame-by-frame check, caption check, and proof that the bytes you upload are the bytes that passed. Use on every final export.
---
# QA

Paths like `scripts/x.sh` are relative to the repo root (the folder that holds the root `SKILL.md`), not to this file.

QA runs on the final file, never on the project. A cut that fails any hard gate is not shown, not scheduled. Fix, re-export, re-run the whole chain.

## Chain
```
scripts/verify_clip.sh masters/ID.mp4              # hard gates + contact sheet
scripts/frame_gate.py  masters/ID.mp4 --dump       # every frame, frozen/flash/black detection
scripts/caption_lint.py "caption" --source-text "..." --title "..."
scripts/sync_check.sh  masters/ID.mp4 --approve    # records SHA-256 + A/V timing
```
Then LOOK. Open the contact sheet. Open the first frame, the last frame and every seam from the dumped frames.

## Hard gates (script exits 1)
- 1080x1920, SAR 1:1, DAR 9:16. Stretched renders (e.g. SAR 60:19) shipped in six early cards before this gate existed `[Fleet]`.
- Overall bitrate >= 8 Mbps (soft, muddy re-encodes fail). `[Taste]`
- Duration >= 15 s (`MIN_DUR` to change). `[Taste]`
- True peak <= -3.0 dBTP, measured on the final encoded file. `[Fleet]`
- Frame gate: no run of >= 4 identical frames, no black frame, no single-frame flash.

## The human half (a script cannot do this)
Step through every frame of the export at native fps, 30 fps x 25 s = 750 frames, check them all, not a 1 fps sample (`frame_gate.py --dump` writes them). Look for: frozen or duplicated frames, seam artifacts at every join (flash frames, half-blended frames), caption legibility at every timestamp (not clipped, not covered, readable on the busy frame), **first frame carries the action or the payoff**, last frame gives a clean loop point back to frame 1. `[Taste]`

Run the 6-point pre-schedule gate. Fail any = do not schedule, log the reason in `ledger.csv`:
1. First-second event?
2. Complete beat?
3. Caption passes the descriptive-caption and source-text checks?
4. No zoom/crop/stretch/blur?
5. Source URL and credit link recorded?
6. Benchmarked against the top-video pattern for this format (see `docs/evidence.md`)?

## Capture stutter is not an edit defect, but it still fails
Realtime capture loses frames and creates duplicate runs. The frame gate flags it, and an audit fails the cut even though the source was clean. Re-capture with the frame-exact route in `skills/clip-edit/SKILL.md`.

## QA on shipped bytes
`sync_check.sh --approve` stores the SHA-256 and A/V timing beside the file (`ID.mp4.qa.json`). Right before upload run `sync_check.sh ID.mp4 --shipped`. If bytes changed (re-encode, re-mux, platform-specific compressed copy), QA is void: re-run the chain on the new file. This check compares container timing (audio/video start offset under 40 ms, duration gap under 120 ms) and byte identity. It cannot hear lip-sync: listen once on the first and last 5 s. (The A/V timing thresholds are this repo's choice, not a platform rule.)

## Independent audit
When a second agent or a human audits, they get the file, caption, title and planned slot, and report PASS/FAIL with evidence. Do not let the producer audit its own cut. Auditors flag; they do not delete.
