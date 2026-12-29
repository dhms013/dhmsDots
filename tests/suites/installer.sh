# shellcheck shell=bash disable=SC2016
# test:summary=A fresh install sets everything up, and a failed step is never reported as complete
# test:covers=install.sh packages/scripts/* packages/pkgList config/* bin/setup-herdr bin/dhms-apply-lock-pam

STATE=.local/state/dhms/migrations

# Run the real install.sh with every module; only system commands are fakes.
fixture() {
  sandbox
  # A writable copy without ignored files, like a fresh clone: the rendered
  # theme is written to themes/current inside the checkout.
  mkdir "$SB/clone"
  (cd "$REPO" && git ls-files -z --cached --others --exclude-standard |
    while IFS= read -rd '' file; do [[ -e $file || -L $file ]] && printf '%s\0' "$file"; done |
    xargs -0 cp -P --preserve=mode --parents -t "$SB/clone") || fail "could not copy the repo"
  SB_MOUNTS+=(--bind "$SB/clone" /home/tester/.dhmsDots)
  fake xdg-settings xdg-mime herdr pkill pgrep killall update-desktop-database hyprctl gsettings makepkg \
    dhms-shell helium-browser update-mime-database
  # install.sh pulls first; the mounted repo is read-only.
  fake git
  fake_script stow 'echo "stow $*" >>"$HOME/calls.log"; [[ -n ${FAKE_FAIL:-} && "stow $*" =~ $FAKE_FAIL ]] && exit 1; exec /usr/bin/stow -d "$HOME/.dhmsDots" -t "$HOME" "$@"'
}

test_fresh_install() {
  local out status name
  fixture
  # The worst case: nothing in the home directory yet.
  rm -rf "$SB_HOME/.config" "$SB_HOME/.local"
  out=$(run bash /home/tester/.dhmsDots/install.sh 2>&1)
  status=$?
  assert_eq "$status" 0 "exit status"$'\n'"$(tail -n 30 <<<"$out")"
  assert_contains "$out" "Setup complete" "success message"
  assert_contains "$(calls)" "systemctl reboot" "reboots at the end"
  assert_eq "$(grep 'set default-web-browser' "$CALLS" | tail -n 1)" \
    "xdg-settings set default-web-browser helium.desktop" "default browser"
  assert_contains "$(calls)" "sudo tee /etc/pam.d/dhms-lock-" "the lock screen can authenticate"
  for name in helium-browser-bin fcitx5 fcitx5-mozc foot shellcheck; do
    grep -qxF "$name" "$SB_HOME/installed" || fail "$name was not installed"
  done
  for name in "$REPO"/packages/migrations/*.sh; do
    [[ -f $SB_HOME/$STATE/${name##*/} ]] || fail "migration ${name##*/} is still pending"$'\n'"$out"
  done
  [[ ! -L $SB_HOME/.local && ! -L $SB_HOME/.config ]] || fail "stow linked a whole home directory into the repo"
  assert_eq "$(cat "$SB_HOME/.config/xdg-terminals.list")" foot.desktop "default terminal"
  assert_lacks "$(calls)" "chmod a+rw" "nothing is made world-writable"
}

test_failed_module_is_reported() {
  local out status
  fixture
  out=$(run "FAKE_FAIL=^stow " bash /home/tester/.dhmsDots/install.sh 2>&1)
  status=$?
  assert_eq "$status" 1 "exit status"$'\n'"$(tail -n 30 <<<"$out")"
  assert_lacks "$out" "Setup complete" "no success message"
  assert_contains "$out" "dotfiles.sh" "the failed module is named"
  assert_lacks "$(calls)" "systemctl reboot" "no automatic reboot"
}

test_failed_package_is_reported() {
  local out
  fixture
  out=$(run "FAKE_FAIL=^(paru|pacman) -S.*helium" bash /home/tester/.dhmsDots/packages/scripts/install.sh 2>&1) &&
    fail "succeeded without helium-browser-bin"
  assert_contains "$out" "helium-browser-bin" "the package is named"
}

test_package_list_has_no_duplicates() {
  assert_eq "$(grep -vE '^\s*(#|$)' "$REPO/packages/pkgList" | sort | uniq -d)" "" "duplicate packages"
}
