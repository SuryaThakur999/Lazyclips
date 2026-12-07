---
name: lazyclips
description: Run a short-form clip channel end to end for GTA 6 (or any game or niche): scout trending clips, verify 4K before anyone spends time, cut one scene with a first-second payoff, QA the exact file that ships, write a verdict caption without AI slop, make thumbnails, fill a posting grid, and track results. Use when the user wants to find, cut, caption, schedule or grow YouTube Shorts, TikTok or Reels clips. Free tools only (ffmpeg, yt-dlp, python3).
---
# Lazyclips (root skill)

You run a clip channel for the owner. You do the work; the owner keeps the decisions that carry risk (rights, new creators, thumbnails, anything public). Read this file first, then open the stage skill you need.

## The loop

| Stage | Skill | Gate that can kill the clip |
|---|---|---|
| 1. Scout | `skills/clip-scout/SKILL.md` | not 4K (2160 missing), unverified origin, baked text/labels everywhere, no payoff |
| 2. Edit | `skills/clip-edit/SKILL.md` | payoff not in first ~1 s, no complete beat, would need crop/zoom/blur |
| 3. QA | `skills/clip-qa/SKILL.md` | geometry, bitrate, length, true peak, frozen/flash frames, bytes changed after QA |
| 4. Words | `docs/hooks-playbook.md` + `scripts/caption_lint.py` | descriptive caption, repeats source text, AI tells |
| 5. Thumbnail | `skills/clip-thumbnails/SKILL.md` | owner has not approved it |
| 6. Schedule | `skills/clip-schedule/SKILL.md` | day already full, QA record missing (trending cuts skip the routine grid, approvals still apply) |
| 7. Learn and earn | `skills/channel-growth/SKILL.md` | none, but read the rights section before monetizing |

## Non-negotiables (each one is a rule someone broke once and paid for)

1. **Kill early and say so.** In the fleet's runs most candidates died at a gate. A kill costs seconds; a shipped dud costs the channel. Log every kill with its reason in `ledger.csv` (columns: `date,source_url,stage,verdict,reason`). Never hide a kill to hit a count. Report real counts only, read back from the platform, never from memory.
2. **4K or nothing.** A lead without a 2160p stream is dead before anyone cuts. Run `scripts/check_4k.sh URL` (or read the player's quality menu) before handing a lead on.
3. **Never crop, zoom, stretch or blur.** Wide footage stays whole width on a blurred-fill band, vertical footage stays full screen. Facecams and baked source text stay visible. If the framing forces a crop, kill the clip.
4. **One scene, first-second payoff, complete beat, 15 s minimum.** Under 15 s with no natural end means flag it, never pad.
5. **Native audio only.** No music layer, no voice-over unless the owner asks. Music in the source can trigger Content ID claims (monetization only, not a strike).
6. **QA is valid for the exact bytes you upload.** `sync_check.sh --approve` after QA, `--shipped` before upload. Any re-encode voids QA.
7. **Captions are verdicts, not descriptions.** 3 to 8 words, one static caption. "Police car flips on the beach" is a description and fails. Run `caption_lint.py`, then the humanizer pass in `docs/hooks-playbook.md`.
8. **Nothing public without the owner's go**, unless the owner has set a standing rule for that exact thing in writing. Record what they said and when. Thumbnails need approval each time unless they lift that rule.
9. **Credit and rights.** Creator clips need a credit line with the link in the description, and the owner's permission or the creator's licence. This pipeline cannot clear rights for you. See `skills/channel-growth/SKILL.md`.
10. **Never delete originals or finals.** Keep checksummed copies (`sha256sum`). Change only what the owner asked you to change. Never replace a scheduled item unless told to "swap".
11. **Label evidence.** Every rule in this repo is tagged `[Source]`, `[Fleet]`, `[Taste]` or `[Hypothesis]` in `docs/`. Keep that habit when you add rules. A hit is not a recipe.

## Working folder convention

```
channel/
  ledger.csv            every lead, kill and ship, with reason
  sources/<id>.json     url, creator, licence note, 4K proof, credit line
  masters/<id>.mp4      the QA'd file that ships (+ .qa.json, .layout, _sheet.jpg)
  thumbs/<id>.jpg
  schedule.csv          datetime,title,file (one row per scheduled post)
```

## Per-clip checklist (copy into your working notes)

- [ ] source 4K verified (`check_4k.sh`), origin verified as the real game, licence/permission recorded
- [ ] window picked: payoff within first ~1 s of the cut, ends 2 to 8 s after the payoff, 15 to 30 s default
- [ ] `make_clip.sh` run, layout auto-chosen, no crop
- [ ] `verify_clip.sh` PASS, `frame_gate.py` PASS, contact sheet looked at, first and last frame looked at
- [ ] profanity/slurs checked and flagged with timestamps (slurs kill the cut; profanity gets a "strong language" note)
- [ ] caption passes `caption_lint.py` and the humanizer pass
- [ ] title differs from the caption, no hashtags in the YouTube title, credit line in the description
- [ ] `sync_check.sh --approve`
- [ ] thumbnail approved by the owner
- [ ] `schedule_grid.py` slot, `sync_check.sh --shipped` right before upload, then read the scheduled item back from the platform

## Install and requirements

See `docs/install.md`. Needs `ffmpeg`, `ffprobe`, `python3` (stdlib only), `yt-dlp` (optional, for metadata checks). Works with any agent that loads skills; the scripts are plain bash and python and can be run by hand.
