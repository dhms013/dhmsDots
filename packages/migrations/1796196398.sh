# shellcheck shell=bash

if pkg-present opencode-bin; then
  echo "Switch opencode-bin to opencode-beta"

  # Let paru resolve the package conflict instead of removing v1 up front.
  paru -S --needed opencode-beta
fi
