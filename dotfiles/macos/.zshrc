source $HOME/dotfiles/dotfiles/common/.zshrc
export DYLD_FALLBACK_LIBRARY_PATH=/opt/homebrew/lib

# Enable Nerd Fonts for pi powerline
export POWERLINE_NERD_FONTS=1
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

eval "$(keychain --eval --quiet --ignore-missing \
  ~/.ssh/id_ado ~/.ssh/id_github ~/.ssh/github-air ~/.ssh/macbook-pro)"

# motherduck cli begin
# Added by MotherDuck install script on Sat 10 Oct 2026 00:47:33 NZDT
export PATH="/Users/adamgreen/.motherduck/bin:$PATH"
# motherduck cli end

# Mount the mini's SMB share at /Volumes/adam - run before opening Traktor
djmount() {
  local v=/Volumes/adam
  if mount | grep -q " on $v "; then
    perl -e 'alarm 5; exec @ARGV' /bin/ls "$v/dj" >/dev/null 2>&1 \
      && { echo "ok - mounted and readable"; return 0 }
    echo "ZOMBIE - quit Traktor, then: diskutil unmount force $v"; return 1
  fi
  [[ -d $v ]] && sudo rmdir "$v"   # empty stub would push the mount to adam-1
  osascript -e 'mount volume "smb://adam@mini.local/adam"' >/dev/null
  if mount | grep -q " on $v "; then
    echo "ok - mounted $v"
  else
    echo "FAILED - is the mini awake?"
    return 1
  fi
}
||||||| Stash base
alias docs="cd ~/Documents/docs"
