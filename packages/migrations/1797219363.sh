echo "Install the linters behind dhms lint"

# shellcheck shell=bash

export PATH="$HOME/.dhmsDots/bin:$PATH"

# bin/dhms-lint is the shared check every agent (Claude Code hook, OpenCode
# plugin, Hermes) and a human runs before calling a dotfiles change done. It
# needs shellcheck for Bash, luac (lua) for the Hyprland Lua config, Qt 6
# qmllint (qt6-declarative) for Quickshell, and jq for JSON manifests. A
# missing linter is only reported as skipped, so install them here.
# pkg-missing goes through pacman -Q, which also matches providers (an AUR
# build such as shellcheck-bin), so one already installed is left alone.
if pkg-missing shellcheck lua qt6-declarative jq; then
  echo "==> Installing linters: shellcheck, lua, qt6-declarative, jq"
  pkgadd shellcheck lua qt6-declarative jq || exit 1
fi
