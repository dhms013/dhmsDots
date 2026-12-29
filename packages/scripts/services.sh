#!/bin/bash

# dhms:summary=Enable and start required services
# dhms:requires-sudo=true

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dhmsDots}"
export PATH="$DOTFILES_DIR/bin:$PATH"

enable_services() {
  local status=0
  echo "==> Enabling services"
  systemctl --user enable --now pipewire.service pipewire-pulse wireplumber || status=1
  # Guarantees the fan/thermal platform profile follows the selected power
  # profile from boot, instead of waiting for a D-Bus activation.
  sudo systemctl enable power-profiles-daemon.service || status=1
  sudo updatedb || status=1
  # Without its PAM service the lock screen cannot check the login.
  dhms-apply-lock-pam || status=1
  return "$status"
}

enable_services
