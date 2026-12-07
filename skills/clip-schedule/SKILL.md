---
name: clip-schedule
description: Place QA'd clips on a posting grid, schedule them on the platform, and read every scheduled item back before reporting. Use after QA and thumbnail approval.
---
# Schedule

Paths like `scripts/x.sh` are relative to the repo root (the folder that holds the root `SKILL.md`), not to this file.

## Grid
`scripts/schedule_grid.py --start YYYY-MM-DD --tz Europe/Berlin --existing schedule.csv --count N`
- Fill a day only while it has fewer than 5 posts (`--per-day`), then move to the next day. `[Taste]`
- Never move, replace or delete an existing slot. A swap needs the owner's explicit word "swap". New clips take free slots. `[Taste]`
- Default grid: 13:00, 16:00, 18:30, 20:30, 22:00 local. This is a starting grid, not a proven best time: in our scraped data (small, TikTok and Instagram only) the top decile clustered around 13:00 and Reels around 20:00 to 22:00 CET `[Fleet]`, and nothing proved a best hour. Post on the grid, then read your own analytics after 48 to 72 hours.
- **Trending rule (standing, from the owner).** If a cut rides a source or theme that is trending right now, schedule it at the earliest time the platform accepts, ignoring the routine slot calendar, so it catches the engagement wave. Non-trending cuts keep the routine grid. `[Taste]`
  - The approval gates still apply: owner clip approval and thumbnail approval come first. The rule changes timing, not approval.
  - It does not move or replace anything already scheduled. The trending cut takes a free time; displacing a slot still needs the owner's word "swap".
  - Record in `ledger.csv` why it counted as trending (what was rising and where you saw it), so the call can be checked against results later. No data in this repo shows that posting earlier raises reach; it is a bet on timeliness.
- Report the real number placed. If the grid cannot hold N clips, say so. The owner's target was 5 a day for a month ahead; the fleet reached about 1 to 2 usable cuts a day because footage, not scheduling, was the bottleneck. Do not pad to hit 5. `[Fleet]`

## Upload
1. Run `sync_check.sh FILE --shipped`. Stop if bytes changed.
2. Upload privately first (platform "private/scheduled"), set title, description, audience setting and the scheduled time in the channel's timezone.
3. Title: hook-first, plain searchable terms (what a viewer would type), no hashtags in the YouTube title, different from the burned caption. Description: credit line (`Clip: <Creator> on YouTube, <url>` or `Footage: <Studio>.`), "Fan-made edit, not affiliated with any game studio." and 3 to 6 tags starting with the game's tag. Add "strong language" if the clip has profanity. No placeholder titles or empty descriptions (an audit found some on live Shorts) `[Fleet]`.
4. Upload size caps in some tools (25 MB in one integration) force a compressed YouTube-only copy; the owner must be told, and QA must be re-run on that copy `[Fleet]`.
5. **Read it back from the platform** (Studio list or scheduled view): title, date and time, visibility. Only then report it, with the link. Counts were wrong twice from memory (16 vs 13 scheduled, 10 vs 13 public) `[Fleet]`. If the platform editor shows no "Saved" confirmation, reload and verify, and say it is unconfirmed.
6. Add the row to `schedule.csv` and `ledger.csv`.

## Content ID
Music inside footage can produce a Content ID claim after upload. In the fleet these said "no impact to your video's reach" and only removed monetization on that clip; they are not strikes `[Fleet]`. Claims are only visible after upload. Note them in the ledger.
