#!/usr/bin/env bash
# Symlink each stage skill into a skills directory so agents list them individually.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); DEST=${SKILLS_DIR:-$HOME/.claude/skills}
mkdir -p "$DEST"
for d in "$HERE"/skills/*/; do n=$(basename "$d"); ln -sfn "$d" "$DEST/$n"; echo "linked $n -> $DEST/$n"; done
echo "scripts live in $HERE/scripts; stage skills reference them as scripts/<name> relative to the repo root."
