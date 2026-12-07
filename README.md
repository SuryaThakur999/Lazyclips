<p align="center"><img src="assets/banner.png" alt="Lazyclips: most clips should die before you edit them" width="100%"></p>

<p align="center">
<a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow.svg"></a>
<img alt="Runs on Claude and any skill-running model" src="https://img.shields.io/badge/works%20with-Claude%20%7C%20any%20skill%20runner-6e56cf">
<img alt="Free and local" src="https://img.shields.io/badge/cost-free%20%26%20local-2ea44f">
<img alt="ffmpeg python3 yt-dlp" src="https://img.shields.io/badge/needs-ffmpeg%20%7C%20python3-blue">
<a href="tests/run_tests.sh"><img alt="Self-test: 18 checks" src="https://img.shields.io/badge/self--test-18%20checks-brightgreen"></a>
</p>

**Lazyclips is an installable skill that runs a short-clip channel end to end.** It scouts clips, checks they are 4K before anyone edits, cuts one scene, checks the exact file that ships, writes the caption, gets the thumbnail approved, and fills the posting grid. Built for GTA 6 Shorts, works for any game or niche. Made by Surya Thakur. MIT.

Not affiliated with amindadgar/lazyclips or lazyclips.pl.

Most clip tools cut long videos and hope. Lazyclips starts from the other end and kills a clip the moment it fails a gate: soft source, late payoff, baked-in text, wrong sync. In our own runs about 4 in 5 candidates die at the gates, and each death costs seconds, not an edit.

## Quick start

```bash
git clone https://github.com/SuryaThakur999/lazyclips.git ~/.claude/skills/lazyclips
~/.claude/skills/lazyclips/install.sh     # optional: registers each stage skill on its own
~/.claude/skills/lazyclips/tests/run_tests.sh   # optional: self-test on generated video, no network
```

Then tell your agent: **"Use the lazyclips skill to scout and cut today's clips."** Any agent that loads `SKILL.md` files can run it. The scripts are plain bash and python, so you can also call them by hand. Needs `ffmpeg`, `python3`, optional `yt-dlp`. Details: [docs/install.md](docs/install.md).

## Output examples

Three real clips from the pipeline, vertical 9:16, burned-in caption, blurred-background fill where the source is wider. Click a preview for the full file in [examples/](examples/). Each links to the live Short where one exists.

<table>
<tr>
<td align="center" width="33%"><a href="examples/attempts-demo.mp4"><img src="assets/attempts-preview.gif" width="240" alt="78 attempts for one stunt"></a><br><b>78 attempts for one stunt</b><br>24 s &middot; <a href="https://www.youtube.com/shorts/mMBzusoBQdc">live Short</a></td>
<td align="center" width="33%"><a href="examples/store-robbery-demo.mp4"><img src="assets/store-robbery-preview.gif" width="240" alt="knowing when to get off"></a><br><b>knowing when to get off</b><br>24 s &middot; <a href="https://youtube.com/shorts/eYp5mbEx-K4">live Short</a></td>
<td align="center" width="33%"><a href="examples/loony-tunes-demo.mp4"><img src="assets/loony-tunes-preview.gif" width="240" alt="Rockstar what in the loony tunes shi is this"></a><br><b>Rockstar what in the loony tunes shi is this</b><br>19 s</td>
</tr>
</table>

A fourth, [Jason takes one call at the marina](https://www.youtube.com/shorts/CDq3oL7xKoI), is a live Short cut from the GTA 6 launch trailer. Its file is not in the repo.

Footage credits: attempts clip, j0tyt (Instagram). Store robbery and the marina cut, Rockstar Games trailer footage. Loony tunes clip, kazen_ttv (Instagram, [source reel](https://www.instagram.com/p/DgJwxokq8ox/)); it was never published on our channel. These are other people's footage, shown as pipeline output examples, not as ours. Open an issue and a file comes down.

These are output examples, not results. They show what the format and QA produce. Reach is a separate question, below.

## Early numbers, small account

The pipeline was run on one new GTA 6 Shorts channel. Its TikTok analytics for Nov 28 to Dec 4: 13.3K post views, 8.1K viewers, 78.4% of views from For You, 46% of viewers in Germany, Switzerland and Austria, est. rewards $0.00. On YouTube the first eight Shorts drew 46 views in total. That is a small sample and no promise.

<p align="center"><img src="assets/proof-tiktok-analytics.png" alt="TikTok analytics of the channel owner, Nov 28 to Dec 4: views, traffic sources, viewer age and locations" width="100%"></p>

The channel owner's own TikTok analytics, cropped to the data panels, values unedited.

## How a clip moves through it

1. **Scout.** Finds trending GTA 6 clips and ranks them.
2. **Verify 4K first.** Reads the player's quality levels and drops anything without 2160. Two real leads died on this check (480p max, 1080p max) before anyone spent time on them.
3. **Cut.** One scene, first-second payoff, the clip ends 2 to 8 s after the payoff. No zooms, no cropping out facecams.
4. **QA on shipped bytes.** The checks run on the final file, not the project.
5. **Caption.** Three to eight words, written as a verdict. A writing test removes anything that describes the picture.
6. **Thumbnail.** Owner approves each one before it ships.
7. **Schedule.** Fills a day up to five posts, then the next day.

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

MIT covers the code and skill files only: `SKILL.md`, `skills/`, `scripts/`, `docs/`, `tests/`, `install.sh`, the banner and the figure layout. The demo footage in `examples/` and `assets/*-preview.gif` belongs to its owners (Rockstar Games, j0tyt, kazen_ttv) and is included only to show pipeline output. The TikTok analytics figure shows the channel owner's own data. None of these are licensed under MIT. Owners can ask for removal through an issue.
