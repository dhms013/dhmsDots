# shellcheck shell=bash
# test:summary=The hardware detection itself: a mistake there would silently skip tests
# test:covers=tests/lib/device.sh

# Point the detection at an invented device.
invent() {
  SYS="$DHMS_TEST_WORK/sys.$$" PROC="$DHMS_TEST_WORK/proc.$$"
  mkdir -p "$SYS/class/"{drm,power_supply,hwmon} "$SYS/module" "$SYS/bus/pci/devices" "$PROC"
}

connector() { # <name> <status>
  mkdir -p "$SYS/class/drm/$1"
  echo "$2" >"$SYS/class/drm/$1/status"
}

test_desktop_with_two_monitors() {
  invent
  connector card0-HDMI-A-1 connected
  connector card1-DP-3 connected
  connector card1-DP-4 disconnected
  mkdir -p "$SYS/module/nvidia_drm" "$SYS/class/hwmon/hwmon3" "$SYS/class/power_supply/mouse"
  echo 5 >"$SYS/class/hwmon/hwmon3/pwm2_enable"
  printf 'Battery\n' >"$SYS/class/power_supply/mouse/type"
  printf 'Device\n' >"$SYS/class/power_supply/mouse/scope"
  assert_eq "$(internal_monitors)" "" "no built-in monitor"
  assert_eq "$(external_monitors)" $'HDMI-A-1\nDP-3' "both monitors are external"
  has_nvidia || fail "NVIDIA driver not found"
  has_pwm_fan || fail "motherboard fan not found"
  ! has_battery || fail "a mouse battery counted as the device's"
}

test_laptop_without_external_monitor() {
  invent
  connector card1-eDP-1 connected
  connector card1-HDMI-A-1 disconnected
  mkdir -p "$PROC/acpi/ibm" "$SYS/class/hwmon/hwmon4" "$SYS/class/power_supply/BAT0"
  touch "$PROC/acpi/ibm/fan"
  echo 2 >"$SYS/class/hwmon/hwmon4/pwm1_enable"
  echo Battery >"$SYS/class/power_supply/BAT0/type"
  assert_eq "$(internal_monitors)" eDP-1 "built-in monitor"
  assert_eq "$(external_monitors)" "" "nothing is plugged in"
  ! has_nvidia || fail "found an NVIDIA driver"
  has_battery || fail "battery not found"
  has_thinkpad_fan || fail "ThinkPad fan not found"
  ! has_pwm_fan || fail "the ThinkPad fan counted as a motherboard fan"
}

test_missing_hardware_skips() {
  local out
  invent
  out=$(needs external-monitor)
  assert_eq "$? $out" "77 skip: no external monitor is connected" "needs"
  ! (needs typo) >/dev/null || fail "accepted unknown hardware"
}
