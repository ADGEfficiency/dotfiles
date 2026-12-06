source $HOME/dotfiles/dotfiles/common/.zshrc
export DYLD_FALLBACK_LIBRARY_PATH=/opt/homebrew/lib

# Enable Nerd Fonts for pi powerline
export POWERLINE_NERD_FONTS=1
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

eval "$(keychain --eval --quiet ~/.ssh/github-air ~/.ssh/macbook-pro)"
eval "$(keychain --eval --quiet ~/.ssh/id_ado ~/.ssh/id_github)"

# motherduck cli begin
# Added by MotherDuck install script on Sat 10 Oct 2026 00:47:33 NZDT
export PATH="/Users/adamgreen/.motherduck/bin:$PATH"
# motherduck cli end
#
alias docs="cd ~/Documents/docs"
