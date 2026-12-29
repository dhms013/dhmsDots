# shellcheck shell=bash
# test:summary=The Hyprland config is valid; keybinds and theme colours load
# test:covers=hypr/.config/hypr/*

test_config_is_valid() {
  local out
  command -v Hyprland >/dev/null || skip "Hyprland is not installed"
  load_config >/dev/null
  out=$(run XDG_RUNTIME_DIR=/tmp Hyprland --verify-config --config /home/tester/.config/hypr/hyprland.lua 2>&1)
  assert_contains "$out" "config ok" "Hyprland --verify-config"
}

test_gum_colours_are_loaded() {
  assert_contains "$(load_config)" "env"$'\t'"GUM_CONFIRM_PROMPT_FOREGROUND"$'\t'"#" "gum colours of the current theme"
}

test_no_duplicate_keybinds() {
  local out
  out=$(load_config) || fail "$out"
  assert_eq "$(awk -F'\t' '$1 == "bind" { print $2 }' <<<"$out" | sort | uniq -d)" "" "keys bound twice"
  [[ $(grep -c '^bind' <<<"$out") -gt 50 ]] || fail "hardly any keybinds were loaded"
}

test_brightness_keys_are_labelled_correctly() {
  local out
  out=$(load_config)
  assert_contains "$out" "bind"$'\t'"SUPER+F5"$'\t'"Brightness down" "F5 label"
  assert_contains "$out" "bind"$'\t'"SUPER+F6"$'\t'"Brightness up" "F6 label"
}
