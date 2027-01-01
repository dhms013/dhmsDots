echo "Install libva-utils so VA-API video decoding can be checked"

# shellcheck shell=bash

export PATH="$HOME/.dhmsDots/bin:$PATH"

if pkg-missing libva-utils; then
  pkgadd libva-utils || exit 1
fi