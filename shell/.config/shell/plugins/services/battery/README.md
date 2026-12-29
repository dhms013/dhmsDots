# Battery service

Low-key UPower watcher (`dhms.battery`, kind `service`) that warns once per discharge cycle and applies power profiles on AC/battery transitions.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.battery`, kinds `["service"]`, entry `Service.qml` |
| `Service.qml` | reads `UPower.displayDevice`, checks every 30s, sends one low-battery warning, applies profiles when `UPower.onBattery` changes, exposes `batteryColor` to the power panel |
| `BatteryModel.js` | pure percentage, discharging state, and one-shot low-battery decision helpers |

## Live config

Stowed to `~/.config/shell/plugins/services/battery/`. First-party services load at startup; disable with `disabledPlugins[]`. No `shell.json` entry and no bar widget. `batteryThreshold` is 10 percent.

## Integration

Uses `Quickshell.Services.UPower`; `dhms-battery-low <level>` sends the notification and `dhms-powerprofiles-set <battery|ac>` applies the profile saved for that power source (queued if the previous call is still running). `PersistentProperties { reloadableId: "dhms-battery" }` preserves `notifiedLowBattery` across in-process QML reloads.

## Generated state

The low-battery flag is managed by Quickshell persistent properties; notification state itself is owned by `dhms.notifications`. No files are written in this directory.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
