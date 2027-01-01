# ThinkPad fan service and heat

For `dhms-fan`, the `dhms-fan-smart` service and an overheating laptop. Sections 1
and 5 also apply to any other systemd service that runs as root.

## 1. Build and install a root service

`packages/fan/` and `bin/setup-fan` are the working example.

1. Keep the script and unit in `packages/<topic>/` and the installer in
   `bin/setup-<topic>`, with a `remove` argument.
2. Get the user's agreement before installing: it writes outside the repo.
3. Have the unit run a root-owned copy in `/usr/local/lib/dhms/`, never the file
   in the repo. Anything able to edit a user-writable file would gain root.
   Rerun the installer after each edit and check the copy with `cmp`.
4. Undo hardware state in `ExecStopPost=`, which also runs after a crash. Keep a
   marker in `RuntimeDirectory=` so it only undoes what the service itself set.
5. If `sudo` needs a password, open the installer with
   `dhms-floating-terminal <absolute path>` so the user can type it there, then
   poll `systemctl is-active <unit>`. Never ask for the password in chat.

## 2. Automatic control from a noisy sensor

- Decide on an average (about 30 s), not single readings. Bursty load moves the
  CPU temperature by several degrees within seconds, so raw readings make the
  fan switch constantly.
- Use separate on and off thresholds plus a minimum time between switches.
- Extend the existing mode and act only in that mode, so a level the user sets
  by hand always wins.
- Take time from `/proc/uptime`, and drop old readings after a gap (suspend).

## 3. ThinkPad fan

- Level 7 is the highest speed the embedded controller regulates; `disengaged`
  is unregulated and faster. In `auto` the firmware decides from a table Linux
  cannot read, so do not state its thresholds.
- `dhms-fan-smart` extends `auto` up to `disengaged`. Its limits are constants at
  the top of `packages/fan/dhms-fan-smart`. `dhms setup fan` installs it; it is
  not part of the bootstrap or a migration.
- Writes need `thinkpad_acpi` loaded with `fan_control=1`. The installer checks
  this but does not set it.
- The fan takes several seconds to reach a new speed; wait before reading RPM.

## 4. Diagnose heat

- Sample for at least 40 s, recording fan level and RPM, CPU temperature,
  package power (`amdgpu` hwmon on AMD) and load together. List the busiest
  processes and the active power profile.
- High temperature at modest power with the fan at full speed suggests dust or
  dried thermal paste. No fan setting fixes that; say so before building one.
- Find out what the user's running jobs are before suggesting to stop them, and
  offer options that keep them running.

## 5. Test

- Put the logic in functions behind a `[[ ${BASH_SOURCE[0]} == "$0" ]]` guard. A
  test can then source the file, replace the hardware reads and writes, and pass
  in simulated time.
- Cover short spikes, a recorded real trace, cooldown, the minimum hold, a manual
  override, a service stop, a gap from suspend and a failed write.
- After installing, watch the real hardware react and read
  `journalctl -u <unit>`. Report which paths ran only in simulation.

## 6. Monitor a longer run

- Cover the load, its end and the cooldown: only that shows the fan returning to
  `auto`. Then compare the switch times with the service's journal.
- Log to CSV every 5 s, with a column for whether the user's job is running.
  Report load and idle separately; one average over both hides the hot part.
- Before starting, check for a monitor that is already running and give the
  script and CSV new names. Two copies writing to one file mix their readings,
  and the second one's header line erases what was logged.
- Read a script that already exists under the chosen name before running it.
- Put the summary at the end of the monitor script, so the results arrive when
  it exits. State how much of the user's job the log covers, and check for gaps.
- Change thresholds only if the log shows a problem. A short spike that the
  firmware handles in `auto` is not one.

## 7. Desktop fan (Super I/O)

- Motherboard Super-I/O chips (Nuvoton NCT67xx, IT87) are not auto-loaded: after
  a reboot there is no hwmon PWM. `dhms-fan` modprobes `nct6775`, `nct6683`,
  `it87` before a write, but `status` and `options` never load or prompt, so
  they report "no hwmon pwmN controller" until something loads the driver.
- Persist with a `/etc/modules-load.d/` drop-in, shipped as a board-gated
  migration that reads `board_name` at runtime: write the drop-in first, then
  modprobe, then re-check. A loaded module with no PWM cannot be fixed by a
  retry, so warn instead of failing.
- On the B650M Pro RS the NCT6799D appears as `hwmon* nct6799`; `pwm2`/`fan2`
  is the CPU fan (`pwm1` is the pump header) and the BIOS runs Smart Fan IV
  (mode 5), so `auto` restores that saved mode.
- Verify with `dhms fan status`; once a `pwmN_enable` exists the test suite's
  `needs pwm-fan` runs the motherboard tests on real hardware instead of
  skipping them.
