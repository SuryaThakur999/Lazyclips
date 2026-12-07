# Install

Requires `ffmpeg` (with `drawtext`, libx264), `ffprobe`, `python3` 3.8+, and optionally `yt-dlp`. No paid service, no API key.

## Claude Code (skills folder)
```
git clone https://github.com/SuryaThakur999/how-to-get-rich-skills.git ~/.claude/skills/gta-shorts-pipeline
```
The root `SKILL.md` loads as the skill `gta-shorts-pipeline` and points to the stage skills under `skills/`. To register each stage skill on its own:
```
~/.claude/skills/gta-shorts-pipeline/install.sh
```
(symlinks `skills/*` into `~/.claude/skills/`; set `SKILLS_DIR` to install elsewhere.)

## Any other agent that loads SKILL.md files
Point it at the repo folder (or copy the folder into its skills directory) and tell it: "Use the gta-shorts-pipeline skill." The scripts are plain bash and python, so any agent with a shell can call them, and so can you.

## No agent at all
Run the scripts by hand. See the table in `SKILL.md` and `tests/run_tests.sh` for a working end-to-end example on generated video.

## Check your setup
```
tests/run_tests.sh
```
Builds a synthetic source, cuts it, and runs every gate (including negative cases that must fail). It needs no network. Fonts: the scripts look for Noto Sans Bold, DejaVu Sans Bold, then Arial Bold; set `FONT=/path/to/bold.ttf` otherwise.

## Platform access
Scheduling uses the platform's own UI or API under your account. The repo does not ship logins. If your agent drives a browser, the owner signs in; never paste passwords into chat.
