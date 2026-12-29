# Power panel

Battery, power-profile, and system-stats bar widget (`dhms.power`, category System).

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.power`, kinds `["bar-widget"]`, entry `barWidget: Panel.qml`, category System |
| `Panel.qml` | UPower battery/mode display, profile chooser, battery stats, rotating status phrases, keyboard cursor, IPC target `dhms.power` (`togglePercentage` and open/close/toggle), inline `showPercentage` toggle |
| `Model.js` | pure profile selection, battery icons/mode labels, and charge-threshold state |

## Live config

Stowed to `~/.config/shell/plugins/panels/power/`. Standard first-party rules apply; add it to `bar.layout.<section>` in `~/.config/shell/shell.json` to show the chip, which stays hidden without a battery. Right-click toggles the percentage; the `showPercentage` setting is written back inline with `shell.updateEntryInline("dhms.power", ...)`.

## Integration

Reads devices through `Quickshell.Services.UPower`, details from `dhms-battery-status --shell`, and the icon color from the `dhms.battery` service; profiles come from `dhms-powerprofiles-list --active-state` and are applied with `dhms-powerprofiles-set <ac|battery> <profile>`. `manageIpc: false` lets the panel own its `IpcHandler`. `dhms-shell shell toggle dhms.power` opens or closes the panel.

## Generated state

No files owned here. Battery and profile values are system state, refreshed every 5s while the panel is open. The panel persists only the inline bar setting; `dhms-powerprofiles-set` saves the chosen profile per power source in `~/.local/state/dhms/powerprofiles/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
