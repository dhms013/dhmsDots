echo "Stow every tracked herdr file and register the agent-toasts plugin"

# shellcheck shell=bash

export PATH="$HOME/.dhmsDots/bin:$PATH"

pkg="$HOME/.dhmsDots/herdr"

# Linked means a real ~/.config/herdr directory (herdr keeps its logs, sockets
# and session state there) in which every tracked file leads to the repo.
herdr_linked() {
  local file
  [[ -d $HOME/.config/herdr && ! -L $HOME/.config/herdr ]] || return 1
  while IFS= read -r file; do
    [[ $HOME/${file#"$pkg/"} -ef $file ]] || return 1
  done < <(find "$pkg" -type f)
}

backup_if_exists() {
  local target="$1"
  if [[ -e $target || -L $target ]]; then
    local ts
    ts="$(date +%Y%m%d-%H%M%S)"
    echo "==> Backing up: $target → ${target}.bak.$ts"
    mv "$target" "${target}.bak.$ts"
  fi
}

# Snapshot the whole directory first. Copy, not move: a running herdr server
# keeps its sockets and session state here and must not lose them.
backup_herdr_dir() {
  local dir="$HOME/.config/herdr" ts
  [[ -d $dir ]] || return 0
  ts="$(date +%Y%m%d-%H%M%S)"
  echo "==> Backing up: $dir → ${dir}.bak.$ts"
  cp -a "$dir" "${dir}.bak.$ts"
}

stow_herdr() {
  local file target
  # Move aside real files in the way; existing stow links are re-stowed. -ef also
  # covers a parent directory that is itself a link into the repo, where moving
  # the target would move the source.
  while IFS= read -r file; do
    target="$HOME/${file#"$pkg/"}"
    [[ $target -ef $file ]] || backup_if_exists "$target"
  done < <(find "$pkg" -type f)
  # File by file (--no-folding), so the directory itself stays real.
  stow --no-folding -R -d "$HOME/.dhmsDots" -t "$HOME" herdr
}

if herdr_linked; then
  echo "==> ~/.config/herdr is already linked"
else
  backup_herdr_dir
  stow_herdr
  if ! herdr_linked; then
    echo "==> ~/.config/herdr could not be linked"
    exit 1
  fi
fi

# Stowing does not register a plugin with herdr; this does. It also installs the
# agent integrations and checks that the plugin can work.
setup-herdr
