# shellcheck shell=bash
# test:summary=Fan control for the kind of fan this device has
# test:covers=bin/dhms-fan packages/fan/* bin/setup-fan

test_thinkpad_status() {
  local out
  needs thinkpad-fan
  sandbox
  out=$(run dhms-fan status) || fail "$out"
  grep -qxE 'level: (auto|disengaged|full-speed|[0-7])' <<<"$out" || fail "no fan level: $out"
  grep -qxE 'speed: [0-9]+' <<<"$out" || fail "no fan speed: $out"
  grep -qxE 'cpu: ([0-9]+°C|n/a)' <<<"$out" || fail "no CPU temperature: $out"
  assert_contains "$(run dhms-fan options)" $'Disengaged\tdisengaged\t' "menu rows"
}

test_thinkpad_refuses_a_percentage() {
  needs thinkpad-fan
  sandbox
  ! run dhms-fan 50 2>/dev/null || fail "accepted a percentage"
  assert_eq "$(calls)" "" "nothing was written"
}

test_motherboard_status() {
  local out
  needs pwm-fan
  sandbox
  out=$(run dhms-fan status) || fail "$out"
  [[ $out =~ pwm:\ [0-9]+/255 ]] || fail "unexpected status: $out"
  grep -qxE 'cpu: ([0-9]+°C|n/a)' <<<"$out" || fail "no CPU temperature: $out"
  if [[ $(cat "$SYS/class/dmi/id/board_name") == "B650M Pro RS" ]]; then
    assert_contains "$out" "channel: pwm2" "this board has the CPU fan on pwm2, and the water pump on pwm1"
  fi
  assert_contains "$(run dhms-fan options)" $'100% max\tmax\t' "menu rows"
}

# Writes go to a copy, so the real fan is left alone.
test_motherboard_sets_the_speed() {
  needs pwm-fan
  sandbox
  mkdir "$SB_HOME/hw"
  echo 5 >"$SB_HOME/hw/pwm2_enable"
  echo 100 >"$SB_HOME/hw/pwm2"
  run DHMS_FAN_HWMON=/home/tester/hw DHMS_FAN_PWM=pwm2 dhms-fan 50 >/dev/null 2>&1 || fail "exit status $?"
  assert_contains "$(calls)" $'sudo tee /home/tester/hw/pwm2_enable\nstdin: 1' "switches to manual"
  assert_contains "$(calls)" $'sudo tee /home/tester/hw/pwm2\nstdin: 127' "50% duty"
}

# Feed the service one reading every 2 s and print each level change.
smart() {
  # shellcheck source=/dev/null
  source "$REPO/packages/fan/dhms-fan-smart"
  # shellcheck disable=SC2034 # read by the sourced script
  FAN="$DHMS_TEST_WORK/fan.$$" MARKER="$DHMS_TEST_WORK/marker.$$"
  fan_set() { printf 'level: %s\n' "$1" >"$FAN"; }
  fan_set "$1"
  shift
  local now=1000 temp count spec i
  for spec in "$@"; do
    temp=${spec%x*} count=${spec#*x}
    for ((i = 0; i < count; i++)); do
      step "$now" "$temp"
      now=$((now + 2))
    done
  done
}

test_smart_fan_engages_and_releases() {
  local out
  needs thinkpad-fan
  out=$(smart auto 92x20 60x100)
  assert_contains "$out" "full speed" "sustained heat"
  assert_contains "$out" "back to auto" "after cooling down"
}

test_smart_fan_ignores_short_bursts() {
  needs thinkpad-fan
  assert_eq "$(smart auto 70x15 95x4 70x15)" "" "an 8 s burst changes nothing"
}

test_smart_fan_respects_a_manual_level() {
  needs thinkpad-fan
  assert_eq "$(smart 3 99x40)" "" "a level set by hand is left alone"
}
