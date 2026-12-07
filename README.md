# GTA Shorts Pipeline

An installable skill that runs a full short-clip channel: it finds clips, checks they are 4K, cuts one scene, checks the result, writes the caption, and schedules the post.

It runs on Claude or any model that loads skills. Everything is free and local.

## Why it exists

Most clip tools cut long videos and hope. This one starts from the other end. A clip is killed early if the source is soft, the payoff is late, or the text is baked in. In our own runs about 4 in 5 candidates die at the gates, and each death costs seconds, not an edit.

## What it does

1. **Scout.** Finds trending GTA 6 clips and ranks them.
2. **Verify 4K first.** Reads the player's quality levels and drops anything without 2160. Two real leads died on this check (480p max, 1080p max) before anyone spent time on them.
3. **Cut.** One scene, first-second payoff, the clip ends 2 to 8 s after the payoff. No zooms, no cropping out facecams.
4. **QA on shipped bytes.** The checks run on the final file, not the project.
5. **Caption.** Three to eight words, written as a verdict. A writing test removes anything that describes the picture.
6. **Thumbnail.** Owner approves each one before it ships.
7. **Schedule.** Fills a day up to five posts, then the next day.

## Install

```
git clone https://github.com/SuryaThakur999/how-to-get-rich-skills.git ~/.claude/skills/gta-shorts-pipeline
~/.claude/skills/gta-shorts-pipeline/install.sh      # optional: registers each stage skill on its own
tests/run_tests.sh                                   # optional: self-test on generated video, no network
```

Any agent that loads `SKILL.md` files can use it: point it at the folder and say "use the gta-shorts-pipeline skill". The scripts are plain bash and python, so you can also run them by hand. Needs `ffmpeg`, `python3`, optional `yt-dlp`. Details: [docs/install.md](docs/install.md).

## What is in the repo

| Path | What it is |
|---|---|
| `SKILL.md` | Root skill: the loop, the non-negotiables, a per-clip checklist |
| `skills/clip-scout` | Finding leads, the 4K and origin pre-verification gate, lead hand-off format |
| `skills/clip-edit` | Window picking, `make_clip.sh`, capture route, content flags |
| `skills/clip-qa` | Hard gates, frame-by-frame check, QA on shipped bytes |
| `skills/clip-thumbnails` | The approved thumbnail recipe and approval flow |
| `skills/clip-schedule` | Posting grid, upload checklist, read-back rule |
| `skills/channel-growth` | What YouTube pays for, the reused-content risk, reading results |
| `scripts/` | `make_clip.sh`, `verify_clip.sh`, `frame_gate.py`, `sync_check.sh`, `check_4k.sh`, `preflight.sh`, `thumbnail.sh`, `schedule_grid.py`, `caption_lint.py` |
| `docs/hooks-playbook.md` | Hook and caption rules, each tagged Source, Fleet or Taste |
| `docs/evidence.md`, `docs/SOURCES.md` | Every finding with its evidence level and the exact URLs |

It is built for GTA 6 and works for any game or niche: change the topics the scout looks for, keep the gates.

## What the research says, and does not say

- Viewers leave early. In one public play log, about a third of recommended plays ended before second 3. Source: ReelsBot.
- Winning GTA clips in our research showed the payoff in the first second and ran 11 to 30 s. That is a pattern in a small sample, not a guarantee. A hit is not a recipe.
- No tool can promise views. Same account, same format, up to 1,000x apart.

Full numbers and links: [docs/SOURCES.md](docs/SOURCES.md). Rules and their evidence level: [docs/hooks-playbook.md](docs/hooks-playbook.md).

## Making money, honestly

YouTube's Partner Program (page read Dec 7, 2026, [source](https://www.youtube.com/creators/earn/youtube-partner-program/)):

- Early tier (fan funding, shopping, no ad revenue): 500 subscribers, 3 public uploads in 90 days, and 3M public Shorts views in 90 days or 3,000 long-form watch hours in 365 days.
- Full tier (ads): 1,000 subscribers and 10M public Shorts views in 90 days or 4,000 long-form watch hours in 365 days.
- Review takes about a month. Terms change; re-read the page.

The bigger risk is footage you did not make. YouTube's reused-content policy covers content repurposed "without adding significant original commentary, substantive modifications, or educational or entertainment value", applies to the whole channel, and applies even if the original creator gave permission ([policy](https://support.google.com/youtube/answer/1311392)). A channel of lightly trimmed third-party clips is unlikely to be monetizable however clean the cuts. Use your own footage and your own words as the backbone, credit creators with links, and tag clips `TRANSFORMED` or `PLAIN` in the ledger to see how the platform treats each. This pipeline cannot clear rights for you. Full plan: [skills/channel-growth](skills/channel-growth/SKILL.md).

## Honest limits

- It does not guarantee reach. Our first eight Shorts got 46 views in total.
- The scout needs a signed-in browser to read quality levels. Plain web search cannot download from YouTube.
- Hook patterns marked "hypothesis" in the playbook are untested.

## License

MIT
