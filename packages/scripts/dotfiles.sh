#!/bin/bash

# dhms:summary=Stow dotfiles and copy supplementary config

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dhmsDots}"

STOW_PKGS=(
  bash btop fastfetch foot ghostty
  hypr hyprland-preview-share-picker
  kitty nvim shell themes tmux
)

# Stowed file by file (--no-folding): the app writes logs, sockets and session
# state into its config dir, which must stay a real, machine-local directory.
NOFOLD_PKGS=(herdr)

backup_if_exists() {
  local target="$1"
  if [ -e "$target" ] || [ -L "$target" ]; then
    # Timestamped: a rerun must never overwrite the .bak holding the
    # user's ORIGINAL config with the previous run's output.
    local ts
    ts="$(date +%Y%m%d-%H%M%S)"
    echo "==> Backing up: $target → ${target}.bak.$ts"
    mv "$target" "${target}.bak.$ts"
  fi
}

resolve_stow_target() {
  local pkg="$1"

  case "$pkg" in
  bash) echo "$HOME/.bashrc" ;;
  *) echo "$HOME/.config/$pkg" ;;
  esac
}

stow_dotfiles() {
  echo "==> Backing up existing configs before stowing"
  for pkg in "${STOW_PKGS[@]}"; do
    target="$(resolve_stow_target "$pkg")"
    backup_if_exists "$target"
  done
  # Snapshot the whole directory (copy: a running app keeps its sockets and
  # state there), then move aside only real files where tracked ones go.
  for pkg in "${NOFOLD_PKGS[@]}"; do
    target="$(resolve_stow_target "$pkg")"
    if [[ -d $target ]]; then
      local ts
      ts="$(date +%Y%m%d-%H%M%S)"
      echo "==> Backing up: $target → ${target}.bak.$ts"
      cp -a "$target" "${target}.bak.$ts"
    fi
    while IFS= read -r file; do
      target="$HOME/${file#"$DOTFILES_DIR/$pkg/"}"
      [[ -L $target ]] || backup_if_exists "$target"
    done < <(find "$DOTFILES_DIR/$pkg" -type f)
  done

  # Real directories, or stow links the whole of ~/.local (or ~/.config) into the
  # repo on a machine that does not have it yet, and apps then write there.
  mkdir -p "$HOME/.config" "$HOME/.local/share/applications"

  echo "==> Stowing dotfiles"
  cd "$DOTFILES_DIR" || exit 1
  # No --adopt: after backup_if_exists there is nothing to adopt, and adopt
  # would silently rewrite repo files with machine-local content if a target
  # slipped through (e.g. a nested path the backup loop did not cover).
  stow "${STOW_PKGS[@]}" || exit 1
  stow --no-folding "${NOFOLD_PKGS[@]}" || exit 1
}

copy_extra_configs() {
  echo "==> Copying extra configs"
  # applications/ was removed: since the quickshell -> dhms shell migration the
  # shell ships its own launchers, so nothing is copied to
  # ~/.local/share/applications from here anymore.
  cp -R "$DOTFILES_DIR/config/"* ~/.config/ || exit 1
  mkdir -p ~/.config/themes/current/
}

restart_terminal() {
  if pgrep -x kitty; then
    killall -SIGUSR1 kitty
  fi

  if pgrep -x ghostty; then
    killall -SIGUSR2 ghostty
  fi
}

stow_dotfiles
copy_extra_configs
"$DOTFILES_DIR/bin/setup-herdr" || echo "==> Herdr setup failed, rerun it with: dhms setup herdr"
restart_terminal
# Whether a terminal was running to reload says nothing about the setup.
exit 0
