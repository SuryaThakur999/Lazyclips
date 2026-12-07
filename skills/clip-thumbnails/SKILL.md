---
name: clip-thumbnails
description: Build and get approval for cover thumbnails of vertical clips using the approved recipe. Use once a cut has passed QA and before it is scheduled.
---
# Thumbnails

Paths like `scripts/x.sh` are relative to the repo root (the folder that holds the root `SKILL.md`), not to this file.

`scripts/thumbnail.sh MASTER.mp4 TIME_SEC "HOOK" thumbs/ID.jpg` (optional `LOGO=/path/logo.png`).

## Recipe (the channel owner approved it, then it became the default) `[Taste]`
- A real frame from the approved master. No crop, no stretch, no blur, no cover.
- Logo (you supply it, a trademarked logo is not shipped here; for GTA the owner used the official wordmark from Wikimedia Commons) in the middle, raised about 10% of frame height above true centre (centre ~y770 on 1080x1920), about 480 px wide.
- Hook text below it (~y1150): white bold, black outline (stroke 4), 3 to 5 words, 92 pt that auto-shrinks.
- The hook differs from the post title and from the burned caption.
- Everything inside the TikTok cover crop: keep text above about y1496.
- Never cover a facecam, a face, baked source captions or comment bubbles. The no-cover rule beats the layout: shift the logo the minimum needed (`LOGO_CY`, `TEXT_Y`).

## Observed in the research sheet (first frames of 25 top GTA 6 TikToks, no causal claim) `[Fleet]`
Big white bold text at the top on 12 of 25, 2 to 6 words; full-bleed gameplay; a red arrow on the detail in one; the game logo bottom right on 1. Faces and reaction shots were mostly on non-GTA channels and streamers.

## Approval flow
1. Build 2 variants per clip (different frame or hook).
2. Send the owner a strip of all of them together with the clip name. Never use one that was not approved. Approval is per thumbnail unless the owner says otherwise in writing. Keep the exact words and date.
3. Store approved ones in `thumbs/` and never delete rejected ones (move to `thumbs/rejected/`).
4. YouTube lets verified accounts upload a custom thumbnail for a Short in Studio (Content > Shorts > edit > Thumbnail); see https://support.google.com/youtube/answer/72431 (read Dec 7, 2026). The recipe also serves TikTok and Instagram covers and long-form uploads. Check the platform's current rule before promising a custom cover.
