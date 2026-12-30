# shellcheck shell=bash disable=SC2016 # backticks are Markdown here
# test:summary=The generated wiki pages list every keybinding and command, and a failed run changes nothing
# test:covers=bin/dhms-wiki-generate bin/dhms-menu-keybinds bin/dhms

fixture() {
  sandbox
  mkdir -p "$SB_HOME/wiki"
  echo "home" >"$SB_HOME/wiki/Home.md"
  fake_script dhms-menu-keybinds 'cat <<EOF
SUPER + Q                           → Close window
SUPER SHIFT + LEFT MOUSE BUTTON     → Move window
SUPER + 0                           → Switch to workspace 10
SUPER + 1                           → Switch to workspace 1
SUPER + 2                           → Switch to workspace 2
SUPER + Z                           → something | brand new
XF86AudioMute                       → Mute
EOF'
}

test_keybindings_are_grouped() {
  local page
  fixture
  run dhms-wiki-generate /home/tester/wiki >/dev/null || fail "exit status $?"
  page=$(<"$SB_HOME/wiki/Keybindings.md")
  assert_contains "$page" '| `SUPER + Q` | Close window |' "a plain chord"
  assert_contains "$page" '| `SUPER + SHIFT + LEFT MOUSE BUTTON` | Move window |' "several modifiers"
  assert_contains "$page" '| `XF86AudioMute` | Mute |' "a key without modifiers"
}

test_numbered_workspaces_share_a_row() {
  local page
  fixture
  run dhms-wiki-generate /home/tester/wiki >/dev/null || fail "exit status $?"
  page=$(<"$SB_HOME/wiki/Keybindings.md")
  assert_contains "$page" '| `SUPER + 1`…`0` | Switch to workspace 1…10 |' "one row"
  assert_lacks "$page" 'workspace 2 |' "no row per workspace"
}

# A new binding must show up even if nobody taught the generator about it.
test_unknown_bindings_are_kept() {
  local page
  fixture
  run dhms-wiki-generate /home/tester/wiki >/dev/null || fail "exit status $?"
  page=$(<"$SB_HOME/wiki/Keybindings.md")
  assert_contains "$page" "## Other" "a group for the rest"
  assert_contains "$page" '| `SUPER + Z` | Something \| brand new |' "escaped for the table"
}

test_every_listed_command_is_there() {
  local page route
  fixture
  run dhms-wiki-generate /home/tester/wiki >/dev/null || fail "exit status $?"
  page=$(<"$SB_HOME/wiki/Commands.md")
  while read -r route; do
    [[ $page == *"| \`$route"* ]] || fail "missing: $route"
  done < <(run dhms commands --json | jq -r '.. | objects | select(.route? and (.hidden | not)) | .route')
}

# Without a running Hyprland only the two browser extension chords are listed.
test_no_hyprland_changes_nothing() {
  fixture
  echo "old" >"$SB_HOME/wiki/Keybindings.md"
  fake_script dhms-menu-keybinds 'echo "SHIFT ALT + L                       → Copy URL from Web App"'
  ! run dhms-wiki-generate /home/tester/wiki >/dev/null 2>&1 || fail "reported success"
  assert_eq "$(<"$SB_HOME/wiki/Keybindings.md")" "old" "the page"
  [[ ! -e $SB_HOME/wiki/Commands.md ]] || fail "wrote the other page"
}

test_refuses_a_folder_that_is_not_a_wiki() {
  fixture
  mkdir "$SB_HOME/other"
  ! run dhms-wiki-generate /home/tester/other >/dev/null 2>&1 || fail "accepted it"
  ! run dhms-wiki-generate >/dev/null 2>&1 || fail "accepted no folder"
  assert_eq "$(ls "$SB_HOME/other")" "" "nothing written"
}
