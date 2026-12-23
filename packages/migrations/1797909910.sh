echo "Clean the pacman cache weekly, keeping the last 2 versions"

# shellcheck shell=bash

export PATH="$HOME/.dhmsDots/bin:$PATH"

# paccache.service reads its extra flags from PACCACHE_ARGS in this file. The
# packaged value is empty, which makes paccache keep 3 versions.
CONF="/etc/conf.d/pacman-contrib"

install_pacman_contrib() {
  if pkg-missing pacman-contrib; then
    echo "==> Installing pacman-contrib"
    pkgadd pacman-contrib
  fi
}

keep_two_versions() {
  # Already set: leave the file alone, so a rerun makes no extra backup.
  grep -qx 'PACCACHE_ARGS=-k2' "$CONF" 2>/dev/null && return 0

  if [[ -f $CONF ]]; then
    local backup
    backup="${CONF}.bak.$(date +%Y%m%d-%H%M%S)"
    echo "==> Backing up: $CONF → $backup"
    sudo cp -a "$CONF" "$backup" || return 1
  fi

  if grep -q '^PACCACHE_ARGS=' "$CONF" 2>/dev/null; then
    sudo sed -i 's/^PACCACHE_ARGS=.*/PACCACHE_ARGS=-k2/' "$CONF"
  else
    echo 'PACCACHE_ARGS=-k2' | sudo tee -a "$CONF" >/dev/null
  fi
}

install_pacman_contrib || exit 1
keep_two_versions || exit 1
sudo systemctl enable --now paccache.timer || exit 1
