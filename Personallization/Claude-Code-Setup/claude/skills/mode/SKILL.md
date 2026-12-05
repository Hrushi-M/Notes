---
name: mode
description: Switch working mode — research, hackathon, project. No argument shows a picker.
argument-hint: "[research|hackathon|project]"
disable-model-invocation: true
---

# /mode

Requested mode: `$ARGUMENTS`

1. If the requested mode is empty or not one of `research`, `hackathon`, `project`, call AskUserQuestion with one single-select question, header "Mode", options:
   - **research** — The truth about a topic: facts with their catches, two agents for and against, a verdict with odds
   - **hackathon** — Win the demo: working end to end, then looks, security, one README and a presentation script
   - **project** — Something to keep or ship: prototype, then security, looks, docs, terms and the full quality bar
2. Read `~/.claude/skills/mode/modes/<mode>.md` and follow it for the rest of the session, until I run `/mode` again.
3. Confirm in one line: `Mode: <mode>` plus that mode's one-line reminder.

The global rules in `~/.claude/CLAUDE.md` apply in every mode. Mode rules win over plugin defaults (e.g. Ponytail) where they conflict.
