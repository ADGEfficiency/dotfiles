#!/usr/bin/env bash
# Collect facts about the Neovim config. Changes nothing in the config.
set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
config="$(cd "$here/../../../config/nvim" && pwd)"
plugins="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy"
out="$(mktemp -d)"
export plugins

check_versions() {
  echo "## Versions"
  nvim --version | head -1
  brew info --json=v2 neovim | python3 -c 'import json, sys; print("available from Homebrew:", json.load(sys.stdin)["formulae"][0]["versions"]["stable"])'
  grep -hE '^- Neovim [0-9]' "$plugins/nvim-treesitter/README.md" | sed 's/^- /nvim-treesitter needs: /'
}

check_plugin() {
  local repo
  repo="$(git -C "$plugins/$1" remote get-url origin | sed -E 's#^(git@github.com:|https://github.com/)##; s#\.git$##')"
  gh api "repos/$repo" --jq "[\"$repo\", .full_name, .archived, .pushed_at[:10]] | @tsv" 2>/dev/null || printf '%s\tLOOKUP FAILED\n' "$repo"
}
export -f check_plugin

check_upstream() {
  echo "## Plugins to look at (archived, renamed, or no push for a year)"
  python3 -c 'import json, sys; print("\n".join(json.load(open(sys.argv[1]))))' "$config/lazy-lock.json" |
    xargs -P 8 -I{} bash -c 'check_plugin "$1"' _ {} | sort |
    python3 -c '
import datetime, sys
year_ago = str(datetime.date.today() - datetime.timedelta(days=365))
rows = [line.rstrip("\n").split("\t") for line in sys.stdin]
for repo, name, *rest in rows:
    if not rest:
        print(repo, name)
        continue
    archived, pushed = rest
    notes = ["archived"] * (archived == "true") + [f"renamed to {name}"] * (repo.lower() != name.lower()) + [f"last push {pushed}"] * (pushed < year_ago)
    if notes:
        print(f"{repo}:", ", ".join(notes))
print(len(rows), "plugins checked")'
}

check_drift() {
  echo "## Lockfile and plugin directory"
  python3 - "$config/lazy-lock.json" "$plugins" <<'PY'
import json, os, sys
locked = set(json.load(open(sys.argv[1])))
installed = set(os.listdir(sys.argv[2]))
print("on disk, not in lockfile:", " ".join(sorted(installed - locked)) or "none")
print("in lockfile, not on disk:", " ".join(sorted(locked - installed)) or "none")
PY
}

check_startup() {
  echo "## Startup time"
  nvim --headless --startuptime "$out/startup.log" +qa >/dev/null 2>&1
  awk '/NVIM STARTED/ { print $1 " ms" }' "$out/startup.log"
}

# Runs alone and first: it is the timing check, and a first start can install parsers.
check_startup >"$out/5"
check_versions >"$out/1" 2>&1 &
check_upstream >"$out/2" 2>&1 &
check_drift >"$out/3" 2>&1 &
nvim --headless "$config/init.lua" -c "luafile $here/probe.lua" >"$out/4" 2>&1 &
wait

for part in 1 2 3 4 5; do
  # Drop the checkhealth progress messages
  grep -v '% checking ' "$out/$part"
  echo
done
