---
name: clip-edit
description: Cut a vertical 1080x1920 Short from a verified source with ffmpeg: pick the window, burn one static caption, normalize audio, never crop or zoom. Use after a lead has passed the scout gates.
---
# Edit

Paths like `scripts/x.sh` are relative to the repo root (the folder that holds the root `SKILL.md`), not to this file.

Tools: `scripts/make_clip.sh`. Free ffmpeg only. Read `docs/hooks-playbook.md` for caption wording and `docs/evidence.md` for why each rule exists and how strong it is.

## Pick the window
- **Payoff or unmistakable setup visible in the first ~1 s.** No intro, no logo, no title card, no fade-in. If the strongest ordering puts the event 2 s in, start the cut later (start on the impact) rather than at the buildup. `[Fleet]`
- **One scene.** Cuts inside the same scene are fine. Prefer one uncut take. No montage, no zoom punches, no karaoke captions on gameplay. `[Fleet][Taste]`
- **Complete beat.** End 2 to 8 s after the payoff (the game's own WASTED card, the crash settling, the reaction). Never end mid-beat, never trim the payoff to hit a duration. `[Fleet][Taste]`
- **Length.** 15 s minimum, default 15 to 30 s, 60 s max, longer only if the beat needs it. If the natural beat is under 15 s, flag it instead of padding. `[Taste]`. Research sweet spot was 11 to 30 s but the 15 s floor is the owner's rule.
- **Jump cuts** inside a strong take are allowed only when invisible at the seam: run `frame_gate.py` and look at every seam.
- To find candidates inside a long source: `ffmpeg -i SRC -vf "select='gt(scene,0.3)',metadata=print:file=-" -an -f null -` for shot boundaries, then contact-sheet the candidate windows at 2 fps and look at them.

## Cut
```
scripts/make_clip.sh SRC START_SEC DUR_SEC "caption line 1\nline 2" masters/ID.mp4
```
- Layout is chosen from the source's real aspect ratio: natively 9:16 stays full screen, everything else becomes a fit-width band over a blurred extended background. Nothing is cropped from the foreground. A 2:1 source fits to width (1080x540), it does not get the 16:9 band height. `LAYOUT=full|band` overrides. `[Taste]` (after a stretched 2:1 render was caught by an MSE check against the source `[Fleet]`)
- Caption: one static caption from frame 0, top of frame, white bold with black outline. `CAP_STYLE=pill` gives a solid pill. Use the pill on only 2 to 3 of every 10 clips so a batch has different styles. `[Taste]` Max 25 characters per line at font size 80; the script shrinks the font (down to 56) for longer lines and warns. Shorter wording is better.
- Caption position defaults to y=330. Never cover a facecam, a face or baked source text: move it with `TOPY`. If the source already carries its own text, add no caption. `[Taste]`
- Encode: H.264, 10 Mbps, 30 fps, `setsar=1` last in the video filter chain (a missing `setsar=1` produced stretched renders in six cards `[Fleet]`), AAC 192k.
- Audio: two-pass loudnorm to about -14 LUFS, then an audio-only limiter pass (`alimiter=limit=0.61:attack=1:release=20`, video stream copied) because AAC overshoots and loudnorm alone failed the true-peak gate on three cuts `[Fleet]`. Always confirm the measured true peak on the final file (<= -3.0 dBTP); `verify_clip.sh` does. Loudness is quality, not a reach lever `[Fleet]`.
- Keep native game audio. No music layer. No voice-over.

## Capturing a source window (when yt-dlp is blocked)
Order of preference: (1) `yt-dlp` with the owner's own cookies (`--cookies-from-browser`) for sources the owner may use, (2) a signed-in browser session. For browser capture, realtime `MediaRecorder` canvas capture drops 10 to 15% of frames and produces duplicate-frame runs that the frame gate flags as stutter `[Fleet]`. The route that gave 1446/1446 frames with zero gaps was: playbackRate 0.1, WebCodecs `VideoEncoder` driven per `requestVideoFrameCallback` frame, VP9 about 14 Mbps, copied out in slices `[Fleet, one real window]`. A frame-stepped canvas export (seek + drawImage per frame) is the slower fallback. Scene-detection copies can be low quality, masters cannot.

## Content flags before anyone sees the cut
Check audio and on-screen text for profanity and slurs. List each occurrence with its timestamp. Slurs kill the cut. Profanity is allowed with a "strong language" note in the description; TikTok and Reels are stricter than YouTube, so tell the owner. Use a transcript check (`whisper` or similar, free) and say it is a transcript check, not a human listen.

## Transformed vs plain
YouTube's monetization policy targets reused content without substantive modification (see `skills/channel-growth/SKILL.md`). Tag each clip `TRANSFORMED` (your own reaction line, a distinctly different edit) or `PLAIN` in `ledger.csv` so you can compare how the platform treats them later. Transformation still obeys the no crop/zoom/blur rule.
