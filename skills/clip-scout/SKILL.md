---
name: clip-scout
description: Find clip leads for a game or niche, pre-verify 4K and origin, and hand producers only leads that can pass the gates. Use before cutting anything.
---
# Scout

Paths like `scripts/x.sh` are relative to the repo root (the folder that holds the root `SKILL.md`), not to this file.

Goal: a short ranked list of leads, each already proven cuttable. Volume is not the goal. In the GTA fleet roughly 1 in 5 scanned creator videos yielded a valid cut `[Fleet]`, so a lead that was never checked wastes a producer's run.

## 1. Find what is moving
Free sources, read-only: the game's subreddits (top of week), YouTube search sorted by upload date and by view count for the game name plus a topic, gta6clips.com-style weekly trackers where they exist, news roundups for the current hook (patch notes, cheats lists, weather events), and Twitch clip categories. Rank topics by: (a) is there a live news hook this week, (b) does it produce a visible event with no sound or game knowledge needed, (c) is it a moment viewers relate to ("oh" reactions, car moments, NPC reactions). Write each topic with its evidence and URL. Mark what you could not verify.

Evidence on formats `[Fleet]`: moments with a visible event in the first second (crash, wipeout, glitch, reaction) did better than plain driving, menus or loot guides. Same-account gaps run up to ~1000x, so do not over-fit to one hit.

## 2. Pre-verify before any lead leaves your hands (this is the gate)
For each candidate URL, in this order, stop at the first failure and log the kill:
1. **4K present.** `scripts/check_4k.sh URL` (reads format metadata, downloads nothing). If the site blocks yt-dlp, open the video in a signed-in browser, start playback muted, open the quality menu and look for 2160p (`hd2160` in the player's levels). About 8 seconds per video. Shorts often top out at 480p to 1080p, which kills them. In the fleet: a vertical Short capped at 480p, a creator video capped at 1080p, both dead before cutting `[Fleet]`.
2. **Origin is the real game.** Compare against official footage. Mods, GTA V-era footage with a new character model, and unlabeled compilations stay parked until proven `[Fleet]`. Never copy a "this is game X" claim without checking.
3. **Baked-in text and branding.** A baked caption on every frame, a stream frame with logo overlays, or a vehicle-name label on every segment cannot be cropped out (no crop rule), so the clip dies `[Fleet]`. A facecam alone is fine, it stays visible.
4. **A payoff exists.** A scene needs a visible beat inside it. Spawn showcases (a vehicle idling on a runway) have none and die `[Fleet]`. A highlight edit with hard cuts is not a single scene.
5. **Rights.** `scripts/preflight.sh URL` prints licence, uploader, title. Commercial game footage is never auto-cleared. Record who allowed use and how. A new creator needs the owner's yes before the clip is scheduled (credit with a link either way).
6. **Not a duplicate** of a scheduled scene or of another producer's lead.

## 3. Hand-off format (one block per lead)
```
LEAD: <creator> - "<title>" - <url>
4K: PASS (2160p, how checked, date)   ORIGIN: real game, checked against <ref>
WHY IT RANKS: <live hook + evidence + source URL>
WINDOW HINT: <timestamp range or "scan needed">   TEXT/FACECAM: <what is baked in>
RIGHTS: <licence / owner permission / new creator needs yes>
HOOK ANGLE: <verdict-style, never descriptive>
```
Say so in the lead when 4K was verified. Producers do not re-verify what you proved, and they kill leads that you did not.

## 4. Honest scoring
Report the pass rate and the kill reasons every round. If nothing passes, say that. Official-footage sources run out (the fleet used up its official trailer footage; re-cuts of trailers drew 1 to 7 views each and were stopped `[Fleet]`), so expect to source from credited creators.
