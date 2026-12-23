#!/usr/bin/env zsh

# a collection of Bash functions

mcd() {
  mkdir -p $1 && cd $1
}

# grep with a few more lines
# $ gl todo ~/code
gl() {
  local pattern=$1
  local directory=$2
  local context_lines=${3:-0}
  rg --hidden --smart-case --line-buffered -A "$context_lines" "$pattern" "$directory"
}

# re-run a shell command every time after a file changes in directory
entrr() {
    if [ $# -lt 2 ]; then
        echo "Usage: watch_and_seed <content_directory> <python_script>"
        return 1
    fi
    directory="$1"
    cmd="$2"
    ls "$directory"/* | entr -s "$cmd"
}

# move a desktop screenshot to pwd
move-screenshot() {
  bash ~/dotfiles/scripts/move-macos-desktop-screenshot.sh $1
}

# search for files to open in $EDITOR
s() {
  bash ~/dotfiles/scripts/search.sh
}

# open the todo note - either general or project specific
todo() {
  bash ~/dotfiles/scripts/todo.sh $1
}

# create a new atomic note
atomic() {
  bash ~/dotfiles/scripts/atomic.sh $1
}

# search for project notes
project() {
  bash ~/dotfiles/scripts/search.sh $PERSONAL_PATH/project
}
alias proj=project

# open a daily note
day() {
  bash ~/dotfiles/scripts/day.sh
}

# open the weekly note
week() {
  "$EDITOR" $PERSONAL_PATH/this-week.md
}

# TODO docs
v() {
  source .venv/bin/activate
  which python
}
alias vinit=v
alias vact=v
vneu() {
  uv venv --python 3.12.13 && source .venv/bin/activate && which python
}
vdel() {
  rm .venv
}

# change a github remote - useful when changing to ssh after cloning
remote() {
  git remote set-url origin $1
}

track() {
  if git show-ref --verify --quiet refs/heads/"$1"; then
    git checkout "$1"
    return
  fi
  git fetch origin "$1" || return
  git checkout -b "$1" "origin/$1"
}

# create branch if it doesn't exist, otherwise change to branch
gb() {
  if git show-ref --verify --quiet refs/heads/"$1"; then
    echo "Switching to branch '$1'"
    git checkout "$1"
  else
    echo "Creating and switching to new branch '$1'"
    git checkout -b "$1"
  fi
}

# git add -u, commit and push
gac() {
  git add -u && git commit -m "$1" && git push origin
}

quote() {
  QUOTES="$PERSONAL_PATH/resource/quotes.md"
  SNIPPETS="$PERSONAL_PATH/resource/random_snippets.md"
  ALL_LINES=$(tail -n +6 "$QUOTES" "$SNIPPETS" | grep -v "^$" | grep -v "^#")
  NUM_LINES=$(echo "$ALL_LINES" | wc -l)
  LINE=$((1 + RANDOM % NUM_LINES))
  echo -n "$ALL_LINES" | sed -n "${LINE}p"
}


#  virtual envs

#  make a pyenv virtual env
#  $ make_env 3.10.6 nemdata
make_env() {
  VERSION=$1
  NAME=$2
  pyenv virtualenv $VERSION $NAME
	echo $NAME > .python-version
}

#  make a pyenv virtual env and install pip requirements
make_env_pip() {
  pyenv virtualenv $1 $2
	echo $2 > .python-version
	source activate $2
	pip install --upgrade pip
	pip install -r requirements.txt
}

#  delete a pyenv virtual env
#  $ delete_env nemdata
delete_env() {
  pyenv virtualenv-delete $1
}


#  utilities for viewing files
json() {
  cat $1 | jq | less
}

csv() {
  cat $1 | ov --column-delimiter "," --column-mode --column-rainbow --header 1
}

parquet() {
  python -c "import pandas as pd; df = pd.read_parquet('${1}'); print(df.columns); print(df.iloc[:3, :9])"
}

parqueti() {
  python -ic "import pandas as pd; df = pd.read_parquet('${1}'); print(df.columns); print(df.iloc[:3, :9])"
}

parquets3() {
  python -ic "from feeds.grid_io.files import S3Parquet; df = S3Parquet('${1}', '${2}').read(); print(df.columns); print(df.iloc[:3, :7])"
}


#  ssh tunnels

#  with key
tunnelk() {
  port=$1
  userhost=$2
  key=$3
  ssh -i $key -N -L "localhost:${port}:localhost:${port}" $userhost
}

#  no key
tunnelnk() {
  port=$1
  userhost=$2
  ssh -N -L "localhost:${port}:localhost:${port}" $userhost
}


#  tmux

tn () {
    CLEAN=$(pwd | tr -d ' ')
    NAME="$(basename $CLEAN)"
    tmux new -s $NAME -c "$(pwd)"
}
alias t='tn'

# toggle a One Light theme for the current tmux session (default is dracula)
# note: window options are set per-window, so windows created while this is
# active get dracula window tabs - re-run the toggle to fix
onelight() {
  if [[ -z "$TMUX" ]]; then
    echo "not in tmux"
    return 1
  fi

  local w
  if [[ -n "$(tmux show -qv @onelight)" ]]; then
    tmux set -u status-style \; set -u status-left \; set -u status-left-length \
         \; set -u status-right \; set -u status-right-length \
         \; set -u message-style \; set -u @onelight
    for w in $(tmux list-windows -F '#{window_id}'); do
      tmux setw -u -t "$w" window-status-format \
           \; setw -u -t "$w" window-status-current-format \
           \; setw -u -t "$w" window-status-separator
    done
  else
    tmux set status-style 'bg=#f0f0f0,fg=#494b53' \
         \; set status-left '#[fg=#4078f2,bold] #S #[default]' \
         \; set status-left-length 40 \
         \; set status-right '#[fg=#a0a1a7]%H:%M ' \
         \; set status-right-length 20 \
         \; set message-style 'bg=#e5e5e6,fg=#494b53' \
         \; set @onelight 1
    for w in $(tmux list-windows -F '#{window_id}'); do
      tmux setw -t "$w" window-status-format '#[fg=#696c77] #I #W ' \
           \; setw -t "$w" window-status-current-format '#[fg=#fafafa,bg=#4078f2] #I #W ' \
           \; setw -t "$w" window-status-separator ''
    done
  fi
}


#  docker

docker_sh () {
    docker exec -it $1 /bin/sh
}

docker_build () {
    NAME=$1
    DOCKERFILE=$2
    docker build -t $NAME . -f $DOCKERFILE --platform linux/amd64
}

docker_run () {
    NAME=$1
    COMMAND=$2
    docker run -it $NAME $COMMAND --platform linux/amd64
}

docker_ip () {
    NAME=$1
    docker inspect -f '{{range.NetworkSettings.Networks}}{{.IPAddress}}{{end}}' $NAME
}

docker_build_run () {
    NAME=$1
    DOCKERFILE=$2
    COMMAND=$3
    build-docker $1 $2
    run-docker $1 $3
}

docker_ls () {
  docker network list
  docker volume list
}

docker_exec_last () {
  docker exec -it "$(docker ps | awk 'NR==2{print $1}')" /bin/bash
}

# dcu [-r|--rebuild] [folder] - open a zsh shell in the devcontainer for folder.
# Re-uses a running container so several shells can attach at once.
# -r removes and rebuilds it, needed after a Dockerfile or devcontainer.json change.
dcu() {
  local cfg="$HOME/dotfiles/.devcontainer/devcontainer.json"
  local rebuild=0
  if [ "$1" = "-r" ] || [ "$1" = "--rebuild" ]; then rebuild=1; shift; fi
  local folder="${1:-$PWD}"
  if [ "$rebuild" -eq 1 ]; then
    devcontainer up --workspace-folder "$folder" --config "$cfg" --remove-existing-container || return
  else
    devcontainer up --workspace-folder "$folder" --config "$cfg" || return
  fi
  devcontainer exec --workspace-folder "$folder" --config "$cfg" zsh
}
