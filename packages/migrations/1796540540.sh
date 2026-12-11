echo "Stow every tracked herdr file, keeping runtime state machine-local"

# shellcheck shell=bash

export PATH="$HOME/.dhmsDots/bin:$PATH"

# Only config.toml was linked into ~/.config/herdr; the plugin sources and
# READMEs were not. Link them file by file (--no-folding) so ~/.config/herdr
# stays a real directory for herdr's logs, sockets and session state.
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
  local pkg="$HOME/.dhmsDots/herdr" file target
  # Move aside real files in the way; existing stow links are re-stowed.
  while IFS= read -r file; do
    target="$HOME/${file#"$pkg/"}"
    [[ -L $target ]] || backup_if_exists "$target"
  done < <(find "$pkg" -type f)
  stow --no-folding -R -d "$HOME/.dhmsDots" -t "$HOME" herdr
}

backup_herdr_dir
stow_herdr
