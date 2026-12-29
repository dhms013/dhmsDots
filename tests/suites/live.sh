# shellcheck shell=bash
# test:summary=Read-only checks of the running desktop; skipped without one. Never restarts anything
# test:covers=shell/.config/shell/* hypr/.config/hypr/* themes/.config/themes/themed/* bin/dhms-shell

shell_pid() { pgrep -u "$UID" -o -x quickshell; }

test_hyprland_has_no_config_errors() {
  local out
  desktop hypr hypr/.config/hypr
  # -i 0: works from a shell outside the session too.
  out=$(timeout 5 hyprctl -i 0 configerrors 2>&1) || skip "Hyprland does not answer: $out"
  assert_eq "$(tr -d '[:space:]' <<<"$out")" "" "hyprctl configerrors"
}

test_shell_answers() {
  desktop shell shell/.config/shell
  assert_eq "$("$REPO/bin/dhms-shell" shell ping 2>&1)" ok "dhms-shell shell ping"
}

# Each log line is judged once per shell process, so an old error does not fail
# every later run.
test_shell_log_has_no_new_errors() {
  local pid seen_file seen=0 total errors
  desktop shell shell/.config/shell
  pid=$(shell_pid) || fail "quickshell is not running"
  seen_file="/tmp/dhms/shell-log-seen.$pid"
  [[ -f $seen_file ]] && seen=$(<"$seen_file")
  quickshell log --pid "$pid" 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' >"$DHMS_TEST_WORK/shell.log"
  total=$(wc -l <"$DHMS_TEST_WORK/shell.log")
  ((total > 0)) || skip "the shell log cannot be read"
  errors=$(tail -n +$((seen + 1)) "$DHMS_TEST_WORK/shell.log" | grep -E '^ *(ERROR|FATAL)|TypeError|ReferenceError|SyntaxError|is not a type')
  echo "$total" >"$seen_file"
  assert_eq "$errors" "" "new errors in the shell log"
}

test_running_shell_has_the_latest_files() {
  local pid newest
  desktop shell shell/.config/shell
  pid=$(shell_pid) || fail "quickshell is not running"
  newest=$(find "$REPO/shell/.config/shell" -type f \( -name '*.qml' -o -name '*.js' \) \
    -newermt "@$(($(date +%s) - $(ps -o etimes= -p "$pid")))" -printf '%P\n' | head -n 1)
  [[ -z $newest ]] || skip "not verified live: $newest changed after the shell started; run dhms restart quickshell"
}
