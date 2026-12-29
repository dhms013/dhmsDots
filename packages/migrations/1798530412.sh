# shellcheck shell=bash

echo "Install yt-dlp for the browser download extension"

export PATH="$HOME/.dhmsDots/bin:$PATH"

if pkg-missing yt-dlp; then
  pkgadd yt-dlp || exit 1
fi
