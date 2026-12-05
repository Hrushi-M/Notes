#!/usr/bin/env bash
# ==============================================================================
# update: one command that updates everything on this machine, then tidies up.
#
#   update            run it in a terminal
#   update --pause    same, but wait for a key at the end (used by the desktop
#                     launcher so the window does not close before you read it)
#
# What it does, in order:
#   1. AI command-line tools   (Claude Code, Codex, pipx and uv tools, plugins)
#   2. Hand-installed apps     (Orca IDE, ArtCraft Launcher: AppImages from GitHub)
#   3. System packages         (pacman + AUR through paru, then Flatpak apps)
#   4. Cleanup                 (orphans, caches, broken links, things to review)
#   5. A summary of what happened
#
# Location: ~/.local/bin/update      Previous version: ~/backup/update.bak-2026-11-15
# ==============================================================================

# Safety switches for the whole script:
#   -u           using a variable that was never set is an error (catches typos)
#   -o pipefail  "a | b" counts as failed if a fails, not only if b fails
# There is deliberately no "-e" (stop at first error): one failed step should
# not prevent the remaining updates. Failures are counted and reported instead.
set -uo pipefail

# --pause: "trap ... EXIT" runs the given command whenever the script ends,
# whether it finishes normally or stops with an error.
if [[ "${1:-}" == "--pause" ]]; then
    trap 'printf "\n"; read -n1 -rsp "Press any key to close this window..."' EXIT
fi

# ------------------------------------------------------------------------------
# Output helpers
# ------------------------------------------------------------------------------
# Colour codes. \033[ starts a terminal colour instruction; RESET ends it.
BOLD="\033[1m"
GREEN="\033[32m"
BLUE="\033[34m"
CYAN="\033[36m"
YELLOW="\033[33m"
RED="\033[31m"
RESET="\033[0m"

# Inside a function, $1 is the first argument it was called with, $2 the second.
log_section() { printf "\n%b=== [%s] %s ===%b\n" "$BOLD$CYAN" "$1" "$2" "$RESET"; }
log_info()    { printf "  %bℹ%b %s\n" "$BLUE" "$RESET" "$1"; }
log_success() { printf "  %b✔%b %s\n" "$GREEN" "$RESET" "$1"; }
log_warn()    { printf "  %b⚠%b %s\n" "$YELLOW" "$RESET" "$1"; }

# Every log_error adds one to FAILS; the last lines of the script use that
# number to decide between "all good" and "N steps failed".
FAILS=0
log_error() {
    printf "  %b✖%b %s\n" "$RED" "$RESET" "$1"
    FAILS=$((FAILS + 1))
}

# Indent whatever a command prints by four spaces: some_command 2>&1 | indent
# ("2>&1" sends error messages down the same pipe as normal output.)
indent() { sed 's/^/    /'; }

# Make sure tools installed in the home folder are found even when this script
# is started from the desktop launcher, which does not read ~/.bashrc.
export PATH="$HOME/.local/bin:$HOME/.local/share/npm/bin:$PATH"

# Ask for the sudo password now, while you are still looking at the window.
# Steps 3 and 4 need it several minutes from now, and a prompt nobody answers
# times out and fails the system update.
# "sudo -v" only checks the password and remembers it for a few minutes.
if ! sudo -v; then
    echo "sudo password is required for the system update. Nothing was changed."
    exit 1
fi
# Keep that remembered password fresh until this script ends: every 60 seconds
# a background loop ("&" = run in the background) renews it. "kill -0 $$" asks
# "is the main script still running?"; when it is not, the loop stops itself.
while kill -0 "$$" 2>/dev/null; do sudo -n true 2>/dev/null; sleep 60; done &

# One list per summary section. Steps add a line with: LIST+=("text")
REPORT_CLIS=()
REPORT_IDES=()
REPORT_SYS=()
REPORT_CLEAN=()

printf "%b" "$BOLD$BLUE"
cat << 'EOF'
  _    _           _       _
 | |  | |         | |     | |
 | |  | |_ __   __| | __ _| |_ ___
 | |  | | '_ \ / _` |/ _` | __/ _ \
 | |__| | |_) | (_| | (_| | ||  __/
  \____/| .__/ \__,_|\__,_|\__\___|
        | |
        |_|
 System & AI Environment Updater
EOF
printf "%b\n" "$RESET"

# ------------------------------------------------------------------------------
# STEP 1: AI command-line tools
# ------------------------------------------------------------------------------
log_section "1/4" "Updating AI Agents & CLI Tools"

# "command -v X" prints where program X lives and fails if it is not installed.
# "&>/dev/null" throws that output away: only the yes/no answer is wanted.
# npm_update LABEL PACKAGE
# Updates one globally installed npm package, but only when npm's registry has
# a different version than the one installed. Reinstalling the same version
# took about 50 seconds per tool for nothing.
npm_update() {
    local label=$1 pkg=$2 cur latest
    # $(...) runs a command and captures what it prints.
    # "npm ls -g" prints a line like "└── @openai/codex@0.169.0"; sed keeps the
    # part after the last "@", which is the installed version.
    cur=$(npm ls -g --depth=0 "$pkg" 2>/dev/null | sed -n "s|.*${pkg}@||p")
    latest=$(npm view "$pkg" version 2>/dev/null)
    if [[ -z "$latest" ]]; then
        log_error "$label: could not ask npm for the latest version"
        REPORT_CLIS+=("$label: v${cur:-?} (update check FAILED)")
    elif [[ "$cur" == "$latest" ]]; then
        log_success "$label is up to date (v$cur)"
        REPORT_CLIS+=("$label: v$cur (Up to date)")
    elif npm install -g "$pkg@latest" 2>&1 | tail -n 3 | indent; then
        log_success "$label updated: v${cur:-?} -> v$latest"
        REPORT_CLIS+=("$label: Updated v${cur:-?} -> v$latest")
    else
        log_error "Failed to update $label"
        REPORT_CLIS+=("$label: v${cur:-?} (update FAILED)")
    fi
}

if command -v npm &>/dev/null; then
    # Claude Code is installed with npm, so npm is the one thing that updates
    # it (backup/update-all.sh only reports the version, it does not update).
    npm_update "Claude Code" "@anthropic-ai/claude-code"
    npm_update "Codex CLI"   "@openai/codex"
fi

# 1.3 Python tools installed with pipx (graphify, git-filter-repo)
if command -v pipx &>/dev/null; then
    log_info "Upgrading pipx applications..."
    pipx_out=$(pipx upgrade-all 2>&1)
    indent <<< "$pipx_out"          # <<< feeds a variable to a command as input
    if grep -q "No packages upgraded" <<< "$pipx_out"; then
        REPORT_CLIS+=("Pipx tools: Up to date")
    else
        REPORT_CLIS+=("Pipx tools: Upgraded (see output above)")
    fi
fi

# 1.4 uv itself, and Python tools installed with "uv tool" (weasyprint)
if command -v uv &>/dev/null; then
    log_info "Updating uv and uv tools..."
    uv self update 2>&1 | tail -n 1 | indent
    if uv tool upgrade --all 2>&1 | indent; then
        REPORT_CLIS+=("uv tools: Checked ($(uv --version 2>/dev/null))")
    else
        log_error "uv tool upgrade failed"
        REPORT_CLIS+=("uv tools: FAILED")
    fi
fi

# 1.5 Claude Code plugins, skills, agent-browser, graphify skill and the local
# backup clones of their repos. All of that lives in a second script.
# "[[ -f FILE ]]" is true when the file exists.
if [[ -f "$HOME/backup/update-all.sh" ]]; then
    log_info "Running Claude Code plugins and tool repos update..."
    tools_log=$(mktemp)                     # temporary file to keep its output
    # "tee" copies the output into the file and also passes it on to the screen.
    bash "$HOME/backup/update-all.sh" 2>&1 | tee "$tools_log" | indent
    if grep -q "No warnings." "$tools_log"; then
        REPORT_CLIS+=("Claude plugins & skills: Checked, no warnings")
    else
        log_warn "Claude tool script reported warnings (see !! lines above)"
        REPORT_CLIS+=("Claude plugins & skills: Checked, WITH WARNINGS")
    fi
    rm -f "$tools_log"
elif command -v npx &>/dev/null; then
    log_info "Updating global agent skills..."
    npx -y skills update -g -y 2>&1 | indent || true
fi

# Desktop launchers look for these programs in ~/.local/bin, so keep a link
# there that points at the real npm-installed program.
# "ln -sf" makes the link, replacing an old one. "|| true" means "never fail".
for tool in claude codex agent-browser; do
    [[ -e "$HOME/.local/share/npm/bin/$tool" ]] &&
        ln -sf "$HOME/.local/share/npm/bin/$tool" "$HOME/.local/bin/$tool" 2>/dev/null || true
done

# ------------------------------------------------------------------------------
# STEP 2: Apps installed by hand as AppImages (pacman does not know about them)
# ------------------------------------------------------------------------------
log_section "2/4" "Checking & Updating IDEs & Desktop Apps"

# gh_latest REPO NAME_PATTERN
# Asks GitHub for the newest release of REPO and prints three words:
#   version  download-url  sha256-checksum
# for the release file whose name matches NAME_PATTERN (a regular expression).
# The small Python program only reads the JSON reply that curl downloaded.
gh_latest() {
    curl -fsS --connect-timeout 5 "https://api.github.com/repos/$1/releases/latest" 2>/dev/null |
        python3 -I -c 'import json, re, sys
r = json.load(sys.stdin)
for a in r["assets"]:
    if re.fullmatch(sys.argv[1], a["name"]):
        print(r["tag_name"].lstrip("v"), a["browser_download_url"], (a.get("digest") or "").removeprefix("sha256:"))
        break' "$2" 2>/dev/null
}

# fetch_verified URL SHA256 DESTINATION
# Downloads URL to DESTINATION and keeps it only if its checksum equals SHA256.
# This is what stops a tampered or half-downloaded file from being installed.
fetch_verified() {
    [[ -n "$2" ]] || { echo "    no published checksum, refusing to install"; return 1; }
    curl -fSL --progress-bar --connect-timeout 10 "$1" -o "$3" &&
        echo "$2  $3" | sha256sum -c --quiet - && chmod +x "$3" || { rm -f "$3"; return 1; }
}

# running_from DIR: true if some running program was started from inside DIR.
# /proc/<number>/exe is a link to the program file of each running process.
running_from() {
    local p
    for p in /proc/[0-9]*/exe; do
        [[ "$(readlink "$p" 2>/dev/null)" == "$1"/* ]] && return 0
    done
    return 1
}

# install_extracted URL SHA256 DIR
# Installs an AppImage unpacked at DIR/squashfs-root:
#   1. download and verify into a temporary "stage" folder inside DIR
#   2. unpack it there
#   3. rename the current copy to squashfs-root.old, move the new one in place
# The .old copy is kept until the next update, so an app that is open right now
# keeps working, and there is something to fall back to.
install_extracted() {
    local dir=$3 stage ok=1          # ok=1 means "failed" until proven otherwise
    if [[ -d "$dir/squashfs-root.old" ]]; then
        if running_from "$dir/squashfs-root.old"; then
            echo "    previous version is still running; restart the app, then run update again"
            return 1
        fi
        rm -rf "$dir/squashfs-root.old"
    fi
    stage=$(mktemp -d "$dir/.stage.XXXXXX") || return 1
    if fetch_verified "$1" "$2" "$stage/app.AppImage" &&
        (cd "$stage" && ./app.AppImage --appimage-extract >/dev/null 2>&1) &&
        [[ -x "$stage/squashfs-root/AppRun" ]]; then
        if mv -T "$dir/squashfs-root" "$dir/squashfs-root.old"; then
            mv -T "$stage/squashfs-root" "$dir/squashfs-root" && ok=0 ||
                mv -T "$dir/squashfs-root.old" "$dir/squashfs-root"   # put the old copy back
        fi
    fi
    rm -rf "$stage"
    return $ok
}

# update_app NAME CURRENT_VERSION LATEST_VERSION URL SHA256 DIR
# Compares the two versions, installs if they differ, and records the result.
update_app() {
    local name=$1 cur=$2 ver=$3
    if [[ -z "$ver" ]]; then                       # -z: the text is empty
        log_error "$name: could not read latest release from GitHub"
        REPORT_IDES+=("$name: v${cur:-?} (update check FAILED)")
    elif [[ "$cur" == "$ver" ]]; then
        log_success "$name is up to date (v$cur)"
        REPORT_IDES+=("$name: v$cur (Up to date)")
    else
        log_info "Updating $name: v${cur:-?} -> v$ver"   # ${cur:-?} = cur, or "?" if empty
        if install_extracted "$4" "$5" "$6"; then
            log_success "$name updated to v$ver (restart it if it is open)"
            REPORT_IDES+=("$name: Updated to v$ver")
        else
            log_error "$name update failed, kept v${cur:-?}"
            REPORT_IDES+=("$name: v${cur:-?} (update FAILED)")
        fi
    fi
}

# 2.1 Orca IDE. Its installed version is written in its own .desktop file.
dir="$HOME/.local/opt/orca"
if [[ -d "$dir/squashfs-root" ]]; then
    cur=$(grep -m1 '^X-AppImage-Version=' "$dir/squashfs-root/orca-ide.desktop" 2>/dev/null | cut -d= -f2)
    # "read -r a b c <<< text" splits the text at spaces into three variables.
    read -r ver url sha <<< "$(gh_latest stablyai/orca 'orca-linux\.AppImage')"
    update_app "Orca IDE" "$cur" "$ver" "$url" "$sha" "$dir"
    ln -sf "$dir/squashfs-root/AppRun" "$HOME/.local/bin/orca"
    ln -sf "$dir/squashfs-root/AppRun" "$HOME/.local/bin/orca-ide"
fi

# 2.2 ArtCraft Launcher. The version comes from the program itself, because its
# .desktop file goes stale after the launcher updates itself. The five ArtCraft
# apps in ~/Applications are updated by the launcher, not by this script.
dir="$HOME/.local/opt/artcraft"
if [[ -d "$dir/squashfs-root" ]]; then
    cur=$("$dir/squashfs-root/usr/bin/artcraft-launcher" --version 2>/dev/null | awk '{print $2}')
    read -r ver url sha <<< "$(gh_latest storytold/craft-launcher 'artcraft-launcher-[0-9.]+-linux-x86_64\.AppImage')"
    update_app "ArtCraft Launcher" "$cur" "$ver" "$url" "$sha" "$dir"
fi

# ------------------------------------------------------------------------------
# STEP 3: System packages (pacman + AUR), then Flatpak apps
# ------------------------------------------------------------------------------
log_section "3/4" "Updating System, AUR & Flatpak Apps"

# paru updates everything pacman manages (the system, VS Code, Brave, Claude
# Desktop, ChatGPT Desktop, Discord, Obsidian...) plus anything from the AUR.
# snap-pac takes a btrfs snapshot before and after, so a bad update can be
# rolled back from the GRUB boot menu.
if command -v paru &>/dev/null; then
    log_info "Updating system packages and AUR apps with paru..."
    # Left interactive on purpose: you review AUR build files and answer
    # conflict questions. Its output is not piped anywhere, or prompts would hide.
    pkgs_before=$(pacman -Q)
    if paru -Syu; then
        # Count packages whose name+version line is new compared with before.
        # "comm -13 A B" prints the lines that are only in B.
        n=$(comm -13 <(sort <<< "$pkgs_before") <(pacman -Q | sort) | wc -l)
        log_success "System & AUR packages checked ($n changed)."
        # (( n )) is true when the number n is not zero.
        if (( n )); then REPORT_SYS+=("System & AUR (paru): $n package(s) updated/installed")
        else REPORT_SYS+=("System & AUR (paru): Already up to date"); fi
    else
        log_error "paru exited with an error, please check output."
        REPORT_SYS+=("System & AUR (paru): FAILED, check output")
    fi
elif command -v pacman &>/dev/null; then
    log_info "Updating system packages with pacman..."
    if sudo pacman -Syu; then
        log_success "System packages updated."
        REPORT_SYS+=("System (pacman): Updated")
    else
        log_error "pacman exited with an error, please check output."
        REPORT_SYS+=("System (pacman): FAILED, check output")
    fi
fi

# Flatpak apps (Arduino IDE, Keypunch) are separate from pacman.
if command -v flatpak &>/dev/null; then
    log_info "Updating Flatpak apps..."
    if flatpak update -y 2>&1 | indent; then
        REPORT_SYS+=("Flatpak apps: Checked")
    else
        log_error "flatpak update failed"
        REPORT_SYS+=("Flatpak apps: FAILED, check output")
    fi
fi

# A kernel update replaces the modules folder of the kernel that is running
# right now. If that folder is gone, new USB devices, VPNs etc. will not load
# until you reboot. "uname -r" prints the running kernel's version.
if [[ ! -d "/usr/lib/modules/$(uname -r)" ]]; then
    log_warn "The kernel was updated: reboot soon."
    REPORT_SYS+=("Kernel: updated, REBOOT NEEDED")
fi

# ------------------------------------------------------------------------------
# STEP 4: Cleanup
# ------------------------------------------------------------------------------
log_section "4/4" "Removing Orphaned Files & Cleaning Caches"

# 4.1 Orphans: packages that were installed only because another package needed
# them, and nothing needs them any more. pacman asks before removing.
log_info "Checking for orphaned packages..."
orphans=$(pacman -Qtdq 2>/dev/null || true)
if [[ -n "$orphans" ]]; then                       # -n: the text is not empty
    log_info "Orphaned packages found (answer n to keep them):"
    # $orphans is left unquoted on purpose so each name becomes its own argument.
    # shellcheck disable=SC2086
    if sudo pacman -Rns $orphans; then
        log_success "Orphaned packages removed."
        REPORT_CLEAN+=("Orphaned packages: Cleaned")
    else
        log_warn "Orphaned packages kept."
        REPORT_CLEAN+=("Orphaned packages: Kept (declined)")
    fi
else
    log_success "No orphaned packages found."
    REPORT_CLEAN+=("Orphaned packages: None")
fi

# 4.2 Package cache (/var/cache/pacman/pkg holds every package ever downloaded).
if command -v paccache &>/dev/null; then
    log_info "Cleaning pacman package cache (keeping last 2 versions; deleting cached files of uninstalled packages)..."
    # Interrupted downloads leave empty "download-xxxx" folders behind, which
    # make "pacman -Sc" print "could not open file" errors. Only empty ones go.
    sudo find /var/cache/pacman/pkg -maxdepth 1 -type d -name 'download-*' -empty -delete
    #   -rk2   keep the 2 newest versions of each installed package
    #   -ruk0  keep nothing for packages that are no longer installed
    if sudo paccache -rk2 2>&1 | indent && sudo paccache -ruk0 2>&1 | indent; then
        REPORT_CLEAN+=("Package cache: Cleaned")
    else
        log_error "paccache failed"
        REPORT_CLEAN+=("Package cache: FAILED")
    fi
fi

# 4.3 Flatpak runtimes that no installed app uses any more
if command -v flatpak &>/dev/null; then
    flatpak uninstall --unused -y 2>&1 | indent || true
fi

# 4.4 npm: check its cache is intact and delete its logs older than 7 days
if command -v npm &>/dev/null; then
    log_info "Verifying npm cache and cleaning stale logs..."
    npm cache verify 2>&1 | indent || true
    find "$HOME/.npm/_logs" -name "*.log" -mtime +7 -delete 2>/dev/null || true
    REPORT_CLEAN+=("NPM cache & logs: Verified")
fi

# 4.5 Links in ~/.local/bin that point at a file which no longer exists.
# "-xtype l" matches exactly those. "-print -delete" lists and removes them.
log_info "Checking for broken symlinks in ~/.local/bin..."
broken=$(find "$HOME/.local/bin" -xtype l -print -delete 2>/dev/null | wc -l)
if (( broken )); then REPORT_CLEAN+=("Broken symlinks: $broken removed")
else REPORT_CLEAN+=("Broken symlinks: None"); fi

# 4.6 Leftover Orca download cache
if [[ -d "$HOME/.cache/orca/appimage" ]]; then
    rm -rf "$HOME/.cache/orca/appimage" 2>/dev/null || true
    REPORT_CLEAN+=("Orca AppImage cache: Removed")
fi

# 4.7 Config files that an update wanted to replace but did not, because you
# had edited yours. pacman saves the new one next to it as "name.pacnew".
# Listed only: merging is a decision, do it with: sudo DIFFPROG=meld pacdiff
# mapfile reads the lines a command prints into a list. ${#list[@]} = its length.
mapfile -t pacnew < <(find /etc -name '*.pacnew' 2>/dev/null)
if (( ${#pacnew[@]} )); then
    log_warn "Unmerged config updates (run: sudo DIFFPROG=meld pacdiff):"
    printf '      %s\n' "${pacnew[@]}"
    REPORT_CLEAN+=("Config updates (.pacnew): ${#pacnew[@]} to review")
else
    REPORT_CLEAN+=("Config updates (.pacnew): None")
fi

# 4.8 Installer files sitting in ~/Downloads. Listed only, never deleted.
log_info "Inspecting ~/Downloads..."
mapfile -t leftovers < <(find "$HOME/Downloads" -maxdepth 1 \( -name "*.AppImage" -o -name "*.deb" -o -name "*.tar.gz" -o -name "squashfs-root" \) 2>/dev/null)
if (( ${#leftovers[@]} )); then
    log_warn "Installer leftovers in ~/Downloads (not deleted, remove them yourself if unneeded):"
    printf '      %s\n' "${leftovers[@]}"
    REPORT_CLEAN+=("Downloads: ${#leftovers[@]} installer file(s) to review")
else
    log_success "Downloads directory is clean."
    REPORT_CLEAN+=("Downloads: Clean")
fi

# ------------------------------------------------------------------------------
# STEP 5: Summary
# ------------------------------------------------------------------------------
printf "\n%b%b================================================================%b\n" "$BOLD" "$GREEN" "$RESET"
printf "%b                      UPDATE SUMMARY REPORT                     %b\n" "$BOLD" "$RESET"
printf "%b%b================================================================%b\n" "$BOLD" "$GREEN" "$RESET"

# print_report TITLE LINE...   "shift" drops the title; "$@" is every line left.
print_report() {
    printf "\n%b[ %s ]%b\n" "$BOLD$CYAN" "$1" "$RESET"
    shift
    local item
    for item in "$@"; do printf "  • %s\n" "$item"; done
}
print_report "CLI & AI Agents"          "${REPORT_CLIS[@]}"
print_report "IDEs & Desktop Apps"      "${REPORT_IDES[@]}"
print_report "System & Repositories"    "${REPORT_SYS[@]}"
print_report "Cleanup & Housekeeping"   "${REPORT_CLEAN[@]}"

# Exit code 0 tells whoever started the script "success"; anything else, "failure".
if (( FAILS == 0 )); then
    printf "\n%b✔ All tasks completed successfully!%b\n\n" "$BOLD$GREEN" "$RESET"
else
    printf "\n%b✖ %d step(s) failed. Scroll up to the ✖ lines.%b\n\n" "$BOLD$RED" "$FAILS" "$RESET"
    exit 1
fi
