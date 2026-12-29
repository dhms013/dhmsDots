# shellcheck shell=bash disable=SC2016
# test:summary=Every monitor connected right now is used and placed correctly, on any device
# test:covers=hypr/.config/hypr/monitor* hypr/.config/hypr/hyprland.lua shell/.config/shell/plugins/bar/Bar.qml

# Monitors Hyprland shows a picture on, as a JSON array with their size in
# layout pixels. Mirrors show another monitor's picture, so they have no place.
active_monitors() {
  desktop hypr hypr/.config/hypr
  timeout 5 hyprctl -i 0 monitors all -j 2>/dev/null >"$DHMS_TEST_WORK/monitors.$$" || skip "Hyprland does not answer"
  jq -c 'map(select((.disabled | not) and .mirrorOf == "none")
    | (if .transform % 2 == 1 then [.height, .width] else [.width, .height] end) as [$w, $h]
    | {name, x, y, w: ($w / .scale | round), h: ($h / .scale | round)})' "$DHMS_TEST_WORK/monitors.$$" >"$DHMS_TEST_WORK/active.$$"
}

active() { jq -r "$1" "$DHMS_TEST_WORK/active.$$"; }

# On (or mirroring) according to Hyprland.
is_on() {
  jq -e --arg name "$1" 'any(.[]; .name == $name and (.disabled | not))' "$DHMS_TEST_WORK/monitors.$$" >/dev/null
}

test_built_in_monitor_is_on() {
  local name
  needs internal-monitor
  active_monitors
  while read -r name; do
    is_on "$name" && continue
    # Turning it off while using another monitor is a normal choice.
    [[ -n $(external_monitors) ]] && skip "$name is off while an external monitor is used"
    fail "$name is off and there is no other monitor"
  done < <(internal_monitors)
}

test_external_monitors_are_on() {
  local name off=""
  needs external-monitor
  active_monitors
  while read -r name; do
    is_on "$name" || off+=" $name"
  done < <(external_monitors)
  assert_eq "$off" "" "connected, but Hyprland does not use it"
}

test_external_monitors_follow_the_config() {
  local rules name want have
  needs external-monitor
  active_monitors
  rules=$(load_config) || fail "$rules"
  while read -r name; do
    want=$(awk -F'\t' -v name="$name" '$1 == "monitor" && $2 == name { print $3 }' <<<"$rules" | tail -n 1)
    have=$(active ".[] | select(.name == \"$name\") | \"\(.x)x\(.y)\"")
    # No fixed position in monitors.lua: Hyprland places it itself.
    [[ $want =~ ^-?[0-9]+x-?[0-9]+$ && -n $have ]] || continue
    assert_eq "$have" "$want" "position of $name"
  done < <(external_monitors)
}

test_monitors_do_not_overlap() {
  active_monitors
  (($(active length) > 1)) || skip "only one monitor is in use"
  assert_eq "$(active '. as $all | range(length) as $i | range($i + 1; length) as $j | $all[$i] as $a | $all[$j] as $b
    | select($a.x < $b.x + $b.w and $b.x < $a.x + $a.w and $a.y < $b.y + $b.h and $b.y < $a.y + $a.h)
    | "\($a.name) and \($b.name)"')" "" "overlapping monitors"
}

# Chromium menus break otherwise; see monitors.lua.
test_a_monitor_sits_at_the_origin() {
  active_monitors
  [[ $(active 'any(.[]; .x == 0 and .y == 0)') == true ]] ||
    fail "no monitor is at 0x0: $(active 'map("\(.name) at \(.x)x\(.y)") | join(", ")')"
}

test_every_monitor_has_the_bar() {
  local with_bar
  active_monitors
  desktop shell shell/.config/shell
  with_bar=$(timeout 5 hyprctl -i 0 layers -j |
    jq -r 'to_entries[] | select(any(.value.levels[][]; .namespace == "dhms-bar")) | .key' | sort)
  [[ -n $with_bar ]] || skip "the bar is hidden"
  assert_eq "$with_bar" "$(active '.[].name' | sort)" "monitors that show the bar"
}
