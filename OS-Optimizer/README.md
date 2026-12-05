# update.sh: one-command machine updater

`update.sh` updates everything on my CachyOS (Arch) laptop in one run: AI CLIs, hand-installed AppImage apps, system and AUR packages, Flatpak apps. Then it cleans up and prints a summary.

It is a copy of the live script at `~/.local/bin/update` (copied 2026-12-05). The same file also sits in [`../Personallization/Claude-Code-Setup/extras/update.sh`](../Personallization/Claude-Code-Setup/extras/update.sh).

## Run it

```bash
update            # in a terminal
update --pause    # same, but waits for a key at the end (used by the desktop launcher)
```

To install it from this folder:

```bash
cp update.sh ~/.local/bin/update && chmod +x ~/.local/bin/update
```

It asks for your sudo password once, at the start, and keeps it fresh in the background until the run ends. Without the password it exits and changes nothing.

## What it updates

### 1. AI command-line tools

| What | How |
|---|---|
| Claude Code (`@anthropic-ai/claude-code`) | `npm install -g`, only when npm has a newer version |
| Codex CLI (`@openai/codex`) | same as Claude Code |
| pipx tools (graphify, git-filter-repo) | `pipx upgrade-all` |
| uv and uv tools (weasyprint) | `uv self update`, then `uv tool upgrade --all` |
| Claude Code plugins, skills, agent-browser, Graphify skill, Impeccable, Ponytail fork, local backup clones of tool repos | runs `~/backup/update-all.sh` (see the note below) |
| Fallback when `update-all.sh` is missing | `npx skills update -g` (global agent skills only) |

It then relinks `claude`, `codex` and `agent-browser` into `~/.local/bin` so the desktop launchers can find them.

### 2. Hand-installed AppImage apps

| App | Source | Installed at |
|---|---|---|
| Orca IDE | GitHub releases, `stablyai/orca` | `~/.local/opt/orca` |
| ArtCraft Launcher | GitHub releases, `storytold/craft-launcher` | `~/.local/opt/artcraft` |

Each download is checked against the sha256 checksum GitHub publishes for the release. A file with no checksum or the wrong one is not installed. The old version is kept as `squashfs-root.old` until the next update, so an app that is open keeps running. The five ArtCraft apps in `~/Applications` are updated by the launcher, not by this script.

### 3. System packages

| What | How |
|---|---|
| Everything pacman manages, plus AUR packages | `paru -Syu`, interactive, so you can review AUR build files and answer conflict prompts. Falls back to `sudo pacman -Syu` if paru is missing. |
| All Flatpak apps (now: Arduino IDE, Keypunch, MailCraft) | `flatpak update -y` |
| Kernel check | warns you to reboot if the running kernel's modules folder was replaced |

snap-pac takes a btrfs snapshot before and after each pacman transaction, so a bad update can be rolled back from the GRUB menu (grub-btrfs).

## What it cleans up

| What | Action |
|---|---|
| Orphaned packages (`pacman -Qtdq`) | `sudo pacman -Rns`, which asks first; answer `n` to keep them |
| Pacman package cache | `paccache -rk2` keeps 2 versions per installed package, `paccache -ruk0` drops cached files of uninstalled packages, and empty `download-*` folders are removed |
| Unused Flatpak runtimes | `flatpak uninstall --unused` |
| npm | `npm cache verify`, deletes npm logs older than 7 days |
| Broken links in `~/.local/bin` | deleted |
| Orca download cache (`~/.cache/orca/appimage`) | deleted |
| `.pacnew` config files in `/etc` | **listed only**. Merge them yourself with `sudo DIFFPROG=meld pacdiff` |
| Installers in `~/Downloads` (`.AppImage`, `.deb`, `.tar.gz`, `squashfs-root`) | **listed only**, never deleted |

## Summary and exit code

At the end it prints a report in four groups (CLIs, apps, system, cleanup). It exits with `0` if every step worked and `1` if any step failed. One failed step does not stop the rest: failures are counted and shown as `✖` lines.

## Requirements

- Arch-based Linux on x86_64 (the AppImage asset names are x86_64).
- `bash`, `sudo`, `curl`, `python3`, `sha256sum`.
- Optional, skipped when missing: `npm`, `pipx`, `uv`, `paru`, `flatpak`, `paccache` (from `pacman-contrib`).
- The app paths are mine (`~/.local/opt/...`). Read the script and change the paths before using it on another machine.

## Known issue (checked 2026-12-05)

`~/backup/update-all.sh` no longer exists on this machine, so step 1 currently uses the fallback (`npx skills update`). Claude plugins, the Ponytail fork, agent-browser, the Graphify skill refresh, Impeccable and the repo backups are **not** being updated. A copy of `update-all.sh` is in [`../Personallization/Claude-Code-Setup/backup/`](../Personallization/Claude-Code-Setup/backup/). Restoring it to `~/backup/` turns that part back on.
