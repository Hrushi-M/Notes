# claude-code-setup

A lean, opinionated [Claude Code](https://claude.com/claude-code) setup: one `/mode` command that switches between three ways of working, a no-sugarcoating master prompt, a hand-picked set of plugins that don't fight each other, and one script that backs up and updates all of them.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/workflow-dark.svg">
  <img alt="/mode branches into three modes: research, hackathon and project. CLAUDE.md rules apply in every mode; /recheck and update-all.sh keep tools current." src="assets/workflow.svg">
</picture>

## Why

The plugin ecosystem is huge, and most "install these 40 plugins" lists make things worse: every enabled plugin loads into every session, and workflow frameworks (ECC, Superpowers, gstack…) give Claude conflicting rules. This setup picks **one tool per job** and puts the workflow in small, on-demand mode files instead.

## Modes

Type `/mode` for a picker, or `/mode <name>` directly. Only the chosen mode's instructions are loaded.

| Mode | What it does |
|---|---|
| `research` | Tests an idea instead of supporting it. Every fact comes with its catch, a source and a date; two agents argue for and against; the verdict gives a base rate, your own odds and a decision threshold. Not just code: studies abroad, careers, startup ideas. |
| `hackathon` | Built to win the demo: clarify → stack → plan → working end to end → looks → security → review → one README → a 300 to 400 word presentation script with likely judge questions. Feature freeze at 70% of the time. |
| `project` | Something to keep or ship: prototype first (with a gate before going on), then security, looks, review, docs and project files (license, terms, privacy policy, security policy, changelog) and a ship check that shows every command it ran. |

The global rules in [`claude/CLAUDE.md`](claude/CLAUDE.md) apply in every mode: honest verdicts that only move on new evidence, concise answers, ask instead of assuming, `opusplan` (Opus plans, Sonnet implements).

## What gets installed

| Tool | Job | Source |
|---|---|---|
| Ponytail (my fork) | Minimal-code, token-lean workflow (the one framework). The fork rewrites four rules so they defer to `CLAUDE.md` | [Hrushikesh-Mysore/ponytail](https://github.com/Hrushikesh-Mysore/ponytail), branch `personal`, forked from [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) |
| Graphify | Codebase → queryable knowledge graph | [Graphify-Labs/graphify](https://github.com/Graphify-Labs/graphify) |
| agent-browser | Headless browser CLI, cheap in tokens | [vercel-labs/agent-browser](https://github.com/vercel-labs/agent-browser) |
| security-audit | Codebase security audit skill | [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) |
| frontend-design + Impeccable | New UI, then audit/polish it | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official), [pbakaus/impeccable](https://github.com/pbakaus/impeccable) |
| diagram-design | Diagrams as HTML/SVG (made the image above) | [cathrynlavery/diagram-design](https://github.com/cathrynlavery/diagram-design) |
| brag + Hyperframes | Turn a project into a launch video | [latent-spaces/brag](https://github.com/latent-spaces/brag), [heygen-com/hyperframes](https://github.com/heygen-com/hyperframes) |

Plus three things written for this setup: the `/mode` skill, the `/recheck` skill, and the `opus-reviewer` agent.

## Setup

**Requirements:** Claude Code, `git`, `python3`, Node.js (`npm`/`npx`) and [`pipx`](https://pipx.pypa.io). Tested on Linux (CachyOS). If `npm install -g` needs `sudo` on your system, set a user prefix first: `npm config set prefix ~/.local/share/npm`.

```bash
git clone https://github.com/Hrushikesh-Mysore/claude-code-setup.git
cd claude-code-setup
./install.sh
```

Options:

| Flag | Effect |
|---|---|
| `--config-only` | Only CLAUDE.md, `/mode`, `/recheck`, `opus-reviewer`, settings. No plugins or tools. |
| `--clone-backups` | Also clone every tool repo into `~/backup/repos` (about 2.5 GB). |

Environment overrides: `CLAUDE_CONFIG_DIR` (default `~/.claude`), `BACKUP_DIR` (default `~/backup`).

What the installer does:

1. Saves your current `CLAUDE.md`, `settings.json` and any same-named skills to `~/.claude/backups/pre-claude-code-setup-<date>/`.
2. Adds the master prompt to the top of `~/.claude/CLAUDE.md`, keeping what was there. Re-running replaces only its own section.
3. Copies `/mode`, `/recheck` and `opus-reviewer`; sets `model: opusplan`, `permissions.defaultMode: auto` and empty `attribution` (no `Co-Authored-By: Claude` in commits or PRs) in `settings.json`.
4. Installs the plugins, skills and CLIs above, then prints any step that failed. It's safe to re-run.

Then restart Claude Code (or run `/reload-plugins`) and type `/mode`.

### After installing

- **opusplan** uses Opus only inside plan mode (Shift+Tab). Outside it you're on Sonnet. CLAUDE.md tells Claude to remind you when the model doesn't fit the task.
- **Auto mode** runs commands without prompting but blocks clearly destructive actions. Claude still asks before pushing, publishing or deleting your files.

## Keeping it up to date

```bash
~/backup/update-all.sh --check    # report what's new, change nothing
~/backup/update-all.sh            # back up repos, then update everything
~/backup/update-all.sh --backup   # only refresh the local repo copies
```

It fast-forwards each local repo copy in `~/backup/repos` (listed in `~/backup/repos.txt`), then updates plugins, skills, agent-browser, Graphify and Impeccable. For the Ponytail fork in `~/Workspace/Tools/ponytail` it reinstalls the plugin when the folder and the installed copy differ, and reports new upstream commits without merging them. If a repo disappears upstream, your copy is left alone; if its history is rewritten, the old history is kept in a `pre-rewrite-<date>` branch. Every run writes a log to `~/backup/logs/`.

> **Supply-chain warning:** updating everything at once means a compromised upstream repo gets installed immediately. Run `--check` first and read the new commits it lists.

### Whole-machine updater (personal)

[`extras/update.sh`](extras/update.sh) is the one-command updater I run as `update`: AI CLIs (Claude Code, Codex, agent-browser, pipx and uv tools, then `update-all.sh`), AppImage apps (Orca, ArtCraft; sha256-verified against the GitHub release), `paru -Syu`, Flatpak, then orphan/cache cleanup. It is written for **my** machine: Arch/CachyOS, x86_64, and my `~/.local/opt` app paths. Missing tools are skipped, but read it and adjust paths before using it. `install.sh` does not install it.

Inside Claude Code, `/recheck` goes further: it researches every installed tool for deprecations, security advisories and better alternatives, and reports a keep / upgrade / replace table with sources. It never installs anything without your approval.

## Deliberately left out

| Skipped | Why |
|---|---|
| ECC, Superpowers, gstack | Second workflow framework = conflicting rules; ECC alone ships 300+ skills |
| Playwright MCP, Lightpanda | agent-browser does the job with far fewer tokens |
| Firecrawl, Perplexity MCP | Paid API keys; the free stack covers research |
| UI UX Pro Max, Taste, Archify | Overlap with frontend-design / Impeccable / diagram-design |
| Caveman, Headroom, claude-mem | CLAUDE.md concision rule, Claude Code's own compaction and memory cover them |

Need one of them? Add it, then add its repo to `~/backup/repos.txt` so it's backed up too.

## Repo layout

```
claude/CLAUDE.md               master prompt
claude/skills/mode/            /mode picker + one file per mode
claude/skills/recheck/         /recheck
claude/agents/opus-reviewer.md Opus code reviewer
backup/update-all.sh           backup + update everything
backup/repos.txt               repos to back up
extras/update.sh               personal whole-machine updater (Arch, my paths)
assets/workflow.py             regenerates the diagram SVGs
install.sh                     set this setup up on a machine
sync.sh                        copy the live setup back into this repo before committing
```

## Uninstall

Restore the files from `~/.claude/backups/pre-claude-code-setup-<date>/`, delete `~/.claude/skills/mode`, `~/.claude/skills/recheck` and `~/.claude/agents/opus-reviewer.md`, and remove plugins with `claude plugin uninstall <name>`.

## License

[MIT](LICENSE). The installed tools have their own licenses.
