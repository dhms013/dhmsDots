echo "Keep the desktop fan PWM driver loaded across reboots"

# shellcheck shell=bash

export PATH="$HOME/.dhmsDots/bin:$PATH"

# The Super-I/O chip on the B650M Pro RS (NCT6799D) is not auto-loaded, so
# after a reboot there is no hwmon PWM for dhms-fan until nct6775 is loaded.
# A modules-load drop-in loads it at boot, and loading it now means the fan
# works without a reboot. Other boards have no such chip to load.

board=$(cat /sys/devices/virtual/dmi/id/board_name 2>/dev/null || true)
if [[ $board != "B650M Pro RS" ]]; then
  echo "==> Board '$board' is not B650M Pro RS; nothing to do"
  exit 0
fi

pwm_present() {
  local h
  for h in /sys/class/hwmon/hwmon*; do
    [[ -e $h/pwm2_enable ]] && return 0
  done
  return 1
}

# The persistent part first: without the drop-in the fix dies with the reboot.
conf=/etc/modules-load.d/dhms-fan.conf
if ! grep -qx nct6775 "$conf" 2>/dev/null; then
  if [[ -f $conf ]]; then
    backup="${conf}.bak.$(date +%Y%m%d-%H%M%S)"
    echo "==> Backing up: $conf → $backup"
    sudo cp -a "$conf" "$backup" || exit 1
  fi
  echo nct6775 | sudo tee "$conf" >/dev/null || exit 1
fi

if pwm_present; then
  echo "==> Fan PWM is already present"
  exit 0
fi

sudo modprobe nct6775 || exit 1

# The same check again. A loaded module with no PWM cannot be fixed by a
# retry, so warn instead of failing; the drop-in still applies at boot.
if pwm_present; then
  echo "==> nct6775 loaded; dhms-fan can control the fan"
else
  echo "==> Warning: nct6775 loaded but no pwm2 appeared — a retry cannot fix this" >&2
fi