# shellcheck shell=bash disable=SC2016
# test:summary=Battery text on a device with a battery, silence on one without
# test:covers=bin/dhms-battery-status

test_battery_holding_at_threshold() {
  local out
  needs battery
  sandbox
  mkdir -p "$SB_HOME/ps/AC" "$SB_HOME/ps/BAT0"
  echo Mains >"$SB_HOME/ps/AC/type"
  echo 1 >"$SB_HOME/ps/AC/online"
  echo 80 >"$SB_HOME/ps/BAT0/charge_control_end_threshold"
  echo 75 >"$SB_HOME/ps/BAT0/charge_control_start_threshold"
  fake_script upower '[[ $1 == -e ]] && echo /org/BAT0 && exit
    printf "  native-path: BAT0\n  state: pending-charge\n  energy-full: 48.2 Wh\n  energy-rate: 0 W\n  percentage: 79%%\n"'
  out=$(run DHMS_POWER_SUPPLY_PATH=/home/tester/ps dhms-battery-status)
  assert_contains "$out" "Holding at 75-80%" "battery text"
}

# The real battery, through upower.
test_battery_status() {
  live
  needs battery
  command -v upower >/dev/null || skip "upower is not installed"
  [[ $("$REPO/bin/dhms-battery-status") =~ [0-9]+% ]] || fail "no percentage: '$("$REPO/bin/dhms-battery-status")'"
}

test_no_battery_prints_nothing() {
  live
  needs no-battery
  assert_eq "$("$REPO/bin/dhms-battery-status")" "" "text without a battery"
}
