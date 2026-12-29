# shellcheck shell=bash

# Helpers for tests/suites/*.sh. Every test runs in its own process, so a test
# may change variables freely; the first failed assertion ends it.

REPO="$DHMSDOTS_PATH"
# shellcheck source=tests/lib/device.sh
source "$REPO/tests/lib/device.sh"

# --- assertions -----------------------------------------------------------
fail() {
  printf '%s\n' "$*"
  exit 1
}

skip() {
  echo "skip: $*"
  exit 77
}

assert_eq() { # <actual> <expected> <what>
  [[ $1 == "$2" ]] || fail "$3"$'\n'"  expected: $2"$'\n'"  actual:   $1"
}

# Enough of a long text to see what went wrong.
excerpt() {
  head -n 15 <<<"$1" | sed 's/^/    /'
  [[ $(wc -l <<<"$1") -le 15 ]] || echo "    ... ($(wc -l <<<"$1") lines)"
}

assert_contains() { # <text> <needle> <what>
  [[ $1 == *"$2"* ]] || fail "$3"$'\n'"  missing: $2"$'\n'"  in:"$'\n'"$(excerpt "$1")"
}

assert_lacks() { # <text> <needle> <what>
  [[ $1 != *"$2"* ]] || fail "$3"$'\n'"  unexpected: $2"$'\n'"  in:"$'\n'"$(excerpt "$1")"
}

# --- sandbox --------------------------------------------------------------
# A throwaway home with no network, no session bus and no view of the real home.
# The repo is mounted read-only at ~/.dhmsDots and /run/repo. System commands
# named with `fake` are replaced by tests/lib/fake, which only logs the call.

sandbox() {
  local reason
  command -v bwrap >/dev/null || skip "bwrap (package bubblewrap) is not installed"
  reason=$(bwrap --ro-bind / / --unshare-net --unshare-pid true 2>&1) ||
    skip "cannot create a sandbox here: ${reason:-bwrap failed}"
  SB=$(mktemp -d "$DHMS_TEST_WORK/sb.XXXXXX") || fail "no scratch directory"
  mkdir -p "$SB/home/.config" "$SB/home/.local/share/applications" "$SB/fakes"
  SB_HOME="$SB/home"
  SB_MOUNTS=()
  CALLS="$SB_HOME/calls.log"
  : >"$CALLS"
  # Never let a test reach these, whatever it runs.
  fake sudo pkexec reboot systemctl pacman paru notify-send uwsm-app gum curl \
    herdr chromium helium-browser brave brave-origin google-chrome google-chrome-stable microsoft-edge-stable
  # shellcheck disable=SC2016
  fake_script getent 'echo "tester:x:1000:1000::/home/tester:/bin/bash"'
}

# Replace commands by the logging stand-in.
fake() {
  local name
  for name in "$@"; do ln -sf /run/repo/tests/lib/fake "$SB/fakes/$name"; done
}

# Replace one command by your own script body: fake_script slurp 'echo hi'
fake_script() {
  printf '#!/bin/bash\n%s\n' "$2" >"$SB/fakes/$1.tmp"
  chmod +x "$SB/fakes/$1.tmp"
  mv -f "$SB/fakes/$1.tmp" "$SB/fakes/$1"
}

# Run a command in the sandbox. Leading NAME=value arguments set its environment.
run() {
  local -a env=()
  while [[ ${1:-} =~ ^[A-Za-z_][A-Za-z0-9_]*= ]]; do
    env+=(--setenv "${1%%=*}" "${1#*=}")
    shift
  done
  bwrap --ro-bind / / --dev /dev --proc /proc --tmpfs /tmp --tmpfs /run --tmpfs /home \
    --bind "$SB_HOME" /home/tester \
    --ro-bind "$REPO" /run/repo --ro-bind "$REPO" /home/tester/.dhmsDots \
    --ro-bind "$SB/fakes" /run/fakes "${SB_MOUNTS[@]}" \
    --unshare-net --unshare-pid --die-with-parent --clearenv \
    --setenv HOME /home/tester --setenv USER tester --setenv LANG C.UTF-8 --setenv TERM dumb \
    --setenv PATH /run/fakes:/home/tester/.dhmsDots/bin:/usr/bin \
    "${env[@]}" --chdir /home/tester "$@"
}

# Link the theme templates and themes into the sandbox home, as stow does.
link_themes() {
  local name
  mkdir -p "$SB_HOME/.config/themes/current"
  for name in themed themeLists; do
    ln -s "../../.dhmsDots/themes/.config/themes/$name" "$SB_HOME/.config/themes/$name"
  done
}

calls() { cat "$CALLS"; }

# --- the running desktop --------------------------------------------------
# For read-only checks of the real system. Skipped with --no-live.
live() { [[ ${DHMS_TEST_LIVE:-true} == true ]] || skip "--no-live"; }

# Only meaningful when the desktop runs this checkout.
desktop() { # <config name> <package path>
  live
  [[ -n ${XDG_RUNTIME_DIR:-} && -d $XDG_RUNTIME_DIR/hypr ]] || skip "no Hyprland session"
  [[ $HOME/.config/$1 -ef $REPO/$2 ]] || skip "the desktop does not use this checkout"
}

# What the Hyprland config sets on this device (see tests/lib/hl.lua). The
# sandbox shows the real /sys, so the config detects the real hardware.
load_config() {
  sandbox
  link_themes
  ln -s ../.dhmsDots/hypr/.config/hypr "$SB_HOME/.config/hypr"
  run dhms-theme-render dhms .config/themes/current/theme
  run lua /run/repo/tests/lib/hl.lua .config/hypr/hyprland.lua
}
