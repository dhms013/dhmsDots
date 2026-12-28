#!/bin/bash

# dhms:summary=Apply GTK/icon theme, render initial theme, link consumers
# dhms:requires-sudo=true

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dhmsDots}"
INITIAL_THEME="dhms"
export PATH="$DOTFILES_DIR/bin:$PATH"

apply_gtk_theme() {
  echo "==> Applying GTK and icon theme"
  gsettings set org.gnome.desktop.interface gtk-theme "adw-gtk3-dark"
  gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"
  gsettings set org.gnome.desktop.interface icon-theme "Yaru-prussiangreen-dark"
  sudo gtk-update-icon-cache /usr/share/icons/Yaru
}

set_initial_theme() {
  echo "==> Setting initial theme: ${INITIAL_THEME}"
  local current=~/.config/themes/current
  local next="$current/next-theme"

  # Render instead of linking the source: themes ship only a palette, and the
  # app configs linked below come from the templates.
  rm -rf "$next"
  mkdir -p "$current"
  dhms-theme-render "$INITIAL_THEME" "$next" || return 1
  # No trailing slash: older installs have a symlink into the repo here.
  rm -rf "$current/theme"
  mv -T "$next" "$current/theme" || return 1
  echo "$INITIAL_THEME" >"$current/theme.name"
  ln -snf ~/.config/themes/current/theme/backgrounds/01-green-street.png ~/.config/themes/current/background
}

set_wallpaper() {
  echo "==> Setting wallpaper"
  dhms-shell -q background set ~/.config/themes/current/background
}

link_theme_consumers() {
  echo "==> Linking theme consumers"
  rm -rf ~/.config/btop/themes/current.theme

  ln -snf ~/.config/themes/current/theme/btop.theme ~/.config/btop/themes/current.theme
  mkdir -p ~/.cache/dhms/nvim-live
  cp -f ~/.config/themes/current/theme/neovim.lua ~/.cache/dhms/nvim-live/neovim.lua
  ln -snf ~/.cache/dhms/nvim-live/neovim.lua ~/.config/nvim/lua/plugins/theme.lua
  ln -sf ~/.config/themes/current/theme/starship.toml ~/.config/starship.toml
}

apply_gtk_theme
set_initial_theme || exit 1
set_wallpaper
link_theme_consumers
