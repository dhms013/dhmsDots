# Monitor panel

Display bar widget (`dhms.monitor`, category System) for brightness, text size, and Hyprland monitor scaling.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.monitor`, kinds `["bar-widget"]`, entry `barWidget: Panel.qml`, category System |
| `Panel.qml` | sections for brightness/text-size sliders and scale presets, wheel/keyboard cursor, IPC `brightness(percent)`, 5s refresh |
| `Model.js` | pure scale preset filtering, brightness clamping/normalizing, and mood-name labels |

## Live config

Stowed to `~/.config/shell/plugins/panels/monitor/`. First-party/disabled-plugin rules apply; add it to `bar.layout.<section>` in `~/.config/shell/shell.json` to show the chip. No settings form.

## Integration

Brightness writes go through `dhms-brightness-display --no-osd --monitor <name> <percent>%` with a debounce; OSD for manual wheel changes comes from `dhms-shell osd show`. Scale presets call `dhms-hyprland-monitor-scaling <scale>`, and current values are read back from Hyprland monitor state. `manageIpc: false` lets the panel own the `dhms.monitor` IPC target.

## Generated state

No files owned here. Brightness/scale are live hardware and compositor state, refreshed periodically or after external changes.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
