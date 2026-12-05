#!/usr/bin/env bash
# sync.sh: copy the live Claude Code setup from this machine into this repo, ready to commit.
# The opposite of install.sh. It changes nothing outside this folder and never commits or pushes.
#   ./sync.sh        copy, then show what changed
set -euo pipefail   # stop on the first error, on unset variables, and on a failed command inside a pipe

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"   # this repo's folder, wherever it is run from
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/backup}"

# Master prompt: copy only my own section. Other tools (graphify) append their own "# ..." blocks
# to the live file, and their installers add those back, so they do not belong in this repo.
python3 -I - "$CLAUDE_DIR/CLAUDE.md" "$SRC/claude/CLAUDE.md" <<'EOF'
import re, sys
text = open(sys.argv[1]).read()
start = text.index("# How to work with me")
nxt = re.search(r"^# (?!How to work with me)", text[start:], re.M)
section = text[start:start + nxt.start()] if nxt else text[start:]
open(sys.argv[2], "w").write(section.rstrip() + "\n")
EOF

# Skills and the reviewer agent: replace the repo copies so deleted files disappear here too.
rm -rf "$SRC/claude/skills/mode" "$SRC/claude/skills/recheck"
cp -r "$CLAUDE_DIR/skills/mode" "$CLAUDE_DIR/skills/recheck" "$SRC/claude/skills/"
cp "$CLAUDE_DIR/agents/opus-reviewer.md" "$SRC/claude/agents/"

# Updaters.
cp "$BACKUP_DIR/update-all.sh" "$BACKUP_DIR/repos.txt" "$SRC/backup/"
cp "$HOME/.local/bin/update" "$SRC/extras/update.sh"

echo "Synced. Changes in this repo:"
git -C "$SRC" status --short
