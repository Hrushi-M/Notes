#!/usr/bin/env bash
# Back up every tool repo locally, then update all installed Claude Code tooling in one go.
#   ./update-all.sh            backup + update everything
#   ./update-all.sh --check    report what's new, change nothing
#   ./update-all.sh --backup   only refresh the local repo copies
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPOS="$DIR/repos" LIST="$DIR/repos.txt" LOGS="$DIR/logs"
MODE="${1:-all}"
export PATH="$HOME/.local/bin:$HOME/.local/share/npm/bin:$PATH"
mkdir -p "$REPOS" "$LOGS"
LOG="$LOGS/update-$(date +%F_%H%M).log"
exec > >(tee -a "$LOG") 2>&1

say()  { printf '\n\033[1m== %s\033[0m\n' "$*"; }
warn() { printf '\033[33m!! %s\033[0m\n' "$*"; WARNINGS+=("$*"); }
WARNINGS=()
check() { [[ "$MODE" == "--check" ]]; }

# ---------- 1. local backups ----------
say "Repo backups ($REPOS)"
while read -r repo; do
  dest="$REPOS/${repo//\//__}"
  if [[ ! -d "$dest/.git" ]]; then
    if check; then echo "[new] $repo (would clone)"; continue; fi
    git clone --quiet "https://github.com/$repo.git" "$dest" && echo "[cloned] $repo" || warn "$repo: clone failed"
    continue
  fi
  if ! git -C "$dest" fetch --quiet --tags origin 2>/dev/null; then
    warn "$repo: fetch failed — upstream may be deleted or private. Local copy kept as-is."
    continue
  fi
  branch=$(git -C "$dest" rev-parse --abbrev-ref HEAD)
  new=$(git -C "$dest" rev-list --count "HEAD..origin/$branch" 2>/dev/null || echo 0)
  if [[ "$new" == 0 ]]; then echo "[ok] $repo up to date"; continue; fi
  echo "[$new new] $repo:"; git -C "$dest" log --oneline -n 5 "HEAD..origin/$branch" | sed 's/^/    /'
  check && continue
  if ! git -C "$dest" merge --quiet --ff-only "origin/$branch" 2>/dev/null; then
    keep="pre-rewrite-$(date +%F)"
    git -C "$dest" branch -f "$keep" HEAD
    git -C "$dest" reset --quiet --hard "origin/$branch"
    warn "$repo: upstream history was rewritten. Old history saved in branch '$keep'."
  fi
done < <(grep -v '^\s*#' "$LIST" | awk 'NF{print $1}')

[[ "$MODE" == "--backup" ]] && { say "Done (backup only). Log: $LOG"; exit 0; }

# ---------- 2. installed tools ----------
say "Claude Code"
# Report only. Claude Code is installed with npm and ~/.local/bin/update upgrades it there;
# "claude update" would mistake the ~/.local/bin/claude link for a second (native) install.
claude --version

say "Claude plugins"
if check; then claude plugin list 2>&1 | grep -E '❯|Version'
else
  # hyperframes is skipped: claude re-clones the whole ~400 MB repo each refresh (~2-4 min). Refresh it weekly by hand.
  while read -r m; do
    claude plugin marketplace update "$m" < /dev/null 2>&1 || warn "marketplace $m could not be refreshed (rerun: claude plugin marketplace update $m)"
  done < <(claude plugin marketplace list < /dev/null 2>/dev/null | awk '/^From /{exit} /❯/{print $2}' | grep -vx hyperframes)
  hf_age=$(python3 -I -c 'import json,os,datetime as d
t=json.load(open(os.path.expanduser("~/.claude/plugins/known_marketplaces.json")))["hyperframes"]["lastUpdated"]
print((d.datetime.now(d.timezone.utc)-d.datetime.fromisoformat(t.replace("Z","+00:00"))).days)' 2>/dev/null || echo "?")
  if [[ "$hf_age" == "?" ]] || (( hf_age >= 7 )); then
    warn "Not done: hyperframes marketplace skipped (slow re-clone), last refreshed $hf_age day(s) ago, weekly refresh is due."
    warn "Run: CLAUDE_CODE_PLUGIN_GIT_TIMEOUT_MS=600000 claude plugin marketplace update hyperframes"
  else
    echo "hyperframes marketplace skipped on purpose (refreshed $hf_age day(s) ago; reminder after 7 days)"
  fi
  claude plugin list 2>/dev/null | awk '/❯/{print $2}' | grep '@' | grep -v '@synced' | while read -r p; do
    claude plugin update "$p" 2>&1 | tail -1
  done
fi

say "Ponytail (personal fork)"
# My edited copy lives in ~/Workspace/Tools/ponytail. Claude Code runs a copy of it from its cache
# and only re-copies when the version number changes, so reinstall whenever the two differ.
fork="$HOME/Workspace/Tools/ponytail"
if [[ -d "$fork/.git" ]]; then
  inst=$(ls -d "$HOME"/.claude/plugins/cache/ponytail-personal/ponytail/*/ 2>/dev/null | tail -1)
  if [[ -n "$inst" ]] && diff -rq -x .git "$fork" "$inst" >/dev/null; then
    echo "installed copy matches the fork"
  elif check; then
    echo "installed copy differs from the fork (would reinstall)"
  else
    claude plugin uninstall ponytail@ponytail-personal < /dev/null >/dev/null 2>&1
    claude plugin install ponytail@ponytail-personal < /dev/null 2>&1 | tail -1
  fi
  # New upstream work is reported, never merged for me: a merge can touch the rules I rewrote.
  if git -C "$fork" fetch --quiet upstream 2>/dev/null; then
    n=$(git -C "$fork" rev-list --count HEAD..upstream/main 2>/dev/null || echo 0)
    if (( n > 0 )); then warn "Ponytail upstream has $n new commit(s). Merge by hand: git -C $fork merge upstream/main"
    else echo "fork is level with upstream"; fi
  else
    warn "Ponytail upstream could not be fetched"
  fi
else
  warn "Ponytail fork folder missing: $fork"
fi

say "Skills (skills.sh: agent-browser, security-audit, brag)"
check && npx -y skills ls -g || npx -y skills update -g -y

say "agent-browser CLI"
cur=$(agent-browser --version 2>/dev/null | awk '{print $2}'); lat=$(npm view agent-browser version 2>/dev/null)
echo "installed $cur, latest $lat"
if ! check && [[ -n "$lat" && "$cur" != "$lat" ]]; then
  npm install -g --allow-scripts=agent-browser agent-browser@latest && agent-browser install
fi

say "Graphify (pipx)"
if check; then pipx list --short 2>/dev/null | grep graphifyy; echo "latest: $(curl -fsS https://pypi.org/pypi/graphifyy/json 2>/dev/null | python3 -I -c "import json,sys; print(json.load(sys.stdin)['info']['version'])" 2>/dev/null)"
else pipx upgrade graphifyy && graphify install --platform claude >/dev/null && echo "skill refreshed"; fi

say "Impeccable"
check && echo "(skipped in --check)" || (cd "$HOME" && npx -y impeccable update -y --global --no-hooks)

say "Summary"
((${#WARNINGS[@]})) && printf '!! %s\n' "${WARNINGS[@]}" || echo "No warnings."
echo "Restart Claude Code to load updated plugins/skills. Log: $LOG"
