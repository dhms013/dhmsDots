# shellcheck shell=bash disable=SC2016
# test:summary=Behaviour of small desktop commands: screenshot, clipboard, notifications, speaker tuning
# test:covers=bin/screenshot bin/dhms-clipboard-open bin/dhms-notification-send bin/dhms-audio-tuning bin/dhms-audio-sink-availability bin/dhms-system-wake bin/dhms-hw-display bin/dhms-osd bin/dhms-network-qr

# One monitor above the laptop panel, with a window on it.
screenshot_fixture() {
  sandbox
  mkdir -p "$SB_HOME/Pictures/Screenshots"
  fake pkill grim satty wl-copy
  fake_script hyprctl 'case $1 in
    monitors) echo "[{\"focused\":true,\"x\":0,\"y\":-1080,\"width\":1920,\"height\":1080,\"scale\":1,\"activeWorkspace\":{\"id\":2}}]" ;;
    clients) echo "[{\"workspace\":{\"id\":2},\"at\":[0,-1080],\"size\":[960,1080]}]" ;;
  esac'
  fake_script pkill 'exit 1'
}

test_screenshot_click_on_a_monitor_above() {
  screenshot_fixture
  fake_script slurp 'echo "1500,-500 1x1"'
  run screenshot smart copy >/dev/null 2>&1
  assert_contains "$(calls)" "grim -g 0,-1080 1920x1080" "a click captures what is under it"
}

test_screenshot_drag_is_kept() {
  screenshot_fixture
  fake_script slurp 'echo "10,-900 300x200"'
  run screenshot smart copy >/dev/null 2>&1
  assert_contains "$(calls)" "grim -g 10,-900 300x200" "a drag captures the selection"
}

test_screenshot_without_wayfreeze() {
  local out
  command -v wayfreeze >/dev/null && skip "wayfreeze is installed here"
  screenshot_fixture
  fake_script slurp 'echo "10,10 300x200"'
  out=$(run screenshot smart copy 2>&1)
  assert_lacks "$out" "command not found" "wayfreeze is optional"
}

clipboard_fixture() {
  sandbox
  fake satty xdg-open
  mkdir -p "$SB_HOME/.local/state/dhms"
  touch "$SB_HOME/shot.png"
  jq -n '[{type: "text", text: "see https://example.com/a?b=1 now"}, {type: "text", text: "plain words"},
    {type: "image", path: "/home/tester/shot.png"}, {type: "text", text: "example.org/x"}]' \
    >"$SB_HOME/.local/state/dhms/clipboard-history.json"
}

test_clipboard_opens_links() {
  clipboard_fixture
  run dhms-clipboard-open --history-index 0 || fail "exit status $?"
  assert_eq "$(calls)" "xdg-open https://example.com/a?b=1" "a link opens in the browser"
  : >"$CALLS"
  run dhms-clipboard-open --history-index 3 || fail "exit status $?"
  assert_eq "$(calls)" "xdg-open https://example.org/x" "a bare domain too"
}

test_clipboard_opens_text_in_the_editor() {
  local file
  clipboard_fixture
  run dhms-clipboard-open --history-index 1 || fail "exit status $?"
  assert_contains "$(calls)" "-e nvim " "text opens in nvim"
  file=$(find "$SB_HOME/.local/state/dhms/clipboard-open" -name '*.txt')
  assert_eq "$(cat "$file")" "plain words" "with its content"
}

test_clipboard_opens_images() {
  clipboard_fixture
  run dhms-clipboard-open --history-index 2 || fail "exit status $?"
  assert_contains "$(calls)" "satty --filename /home/tester/shot.png" "an image opens in satty"
}

test_notification_arguments() {
  sandbox
  fake canberra-gtk-play
  run dhms-notification-send -g X -u critical "Title" "Body" --exec "mpv -- a" || fail "exit status $?"
  assert_contains "$(calls)" "--hint=string:dhms-exec:mpv -- a Title Body" "options after the text still count"
  ! run dhms-notification-send -g 2>/dev/null || fail "accepted -g without a value"
}

test_speaker_tuning_is_harmless_without_tunings() {
  local out
  sandbox
  fake pactl
  out=$(run dhms-audio-tuning status 2>&1) || fail "$out"
  assert_contains "$out" "nothing ships for this laptop" "status"
  assert_lacks "$out" "unbound variable" "status"
}
