# shellcheck shell=bash

# What hardware does this device really have? Read from the system each time,
# never from the host name or the git branch: anyone may run this repo on
# anything. Sourced by lib.sh and by bin/dhms-test for the report.
#
# DHMS_TEST_SYS and DHMS_TEST_PROC point the detection at a copy, for its own
# tests.
SYS="${DHMS_TEST_SYS:-/sys}"
PROC="${DHMS_TEST_PROC:-/proc}"

# Names of the connected monitors, one per line, such as eDP-1 or HDMI-A-1.
connected_monitors() {
  local dir name
  for dir in "$SYS"/class/drm/card*-*; do
    [[ $(cat "$dir/status" 2>/dev/null) == connected ]] || continue
    name=${dir##*/}
    name=${name#card*-}
    [[ $name == Writeback* ]] || echo "$name"
  done
}

# The same prefixes as is_internal() in hypr/.config/hypr/monitor-mirror.lua.
internal_monitors() { connected_monitors | grep -E '^(eDP|LVDS|DSI)-'; }
external_monitors() { connected_monitors | grep -vE '^(eDP|LVDS|DSI)-'; }

# Kernel drivers of the graphics cards, one per line.
graphics_drivers() {
  local dir
  for dir in "$SYS"/bus/pci/devices/*; do
    [[ $(cat "$dir/class" 2>/dev/null) == 0x03* && -e $dir/driver ]] || continue
    basename "$(readlink -f "$dir/driver")"
  done | sort -u
}

# Loaded, not just present: the config decides by the driver as well.
has_nvidia() { [[ -d $SYS/module/nvidia_drm ]]; }

# A battery that powers the device, not one inside a mouse or headset.
has_battery() {
  local dir
  for dir in "$SYS"/class/power_supply/*; do
    [[ $(cat "$dir/type" 2>/dev/null) == Battery && $(cat "$dir/scope" 2>/dev/null) != Device ]] && return 0
  done
  return 1
}

has_thinkpad_fan() { [[ -r $PROC/acpi/ibm/fan ]]; }

# A motherboard fan that dhms-fan can control. Its driver may need loading first
# (dhms-fan does that), and until then there is nothing to test.
has_pwm_fan() {
  local file
  has_thinkpad_fan && return 1
  for file in "$SYS"/class/hwmon/hwmon*/pwm[12]_enable; do
    [[ -e $file ]] && return 0
  done
  return 1
}

describe_device() {
  local names internal external
  names=$(cat "$SYS"/class/dmi/id/{product_family,product_name,board_name} 2>/dev/null | awk 'NF && !seen[$0]++' | paste -sd/)
  internal=$(internal_monitors | paste -sd' ')
  external=$(external_monitors | paste -sd' ')
  echo "Device: ${names:-unknown}"
  echo "  built-in monitor:  ${internal:-none}"
  echo "  external monitors: $(external_monitors | wc -l)${external:+ ($external)}"
  echo "  graphics driver:   $(graphics_drivers | paste -sd' ')"
  echo "  battery:           $(has_battery && echo yes || echo no)"
  if has_thinkpad_fan; then
    echo "  fan control:       ThinkPad"
  elif has_pwm_fan; then
    echo "  fan control:       motherboard"
  else
    echo "  fan control:       none found"
  fi
}

# Skip the test unless this device has the hardware it is about.
needs() {
  case $1 in
  internal-monitor) [[ -n $(internal_monitors) ]] || skip "this device has no built-in monitor" ;;
  external-monitor) [[ -n $(external_monitors) ]] || skip "no external monitor is connected" ;;
  nvidia) has_nvidia || skip "this device does not use the NVIDIA driver" ;;
  no-nvidia) ! has_nvidia || skip "this device uses the NVIDIA driver" ;;
  battery) has_battery || skip "this device has no battery" ;;
  no-battery) ! has_battery || skip "this device has a battery" ;;
  thinkpad-fan) has_thinkpad_fan || skip "this device has no ThinkPad fan" ;;
  pwm-fan) has_pwm_fan || skip "no motherboard fan control found on this device" ;;
  *) fail "needs: unknown hardware '$1'" ;;
  esac
}
