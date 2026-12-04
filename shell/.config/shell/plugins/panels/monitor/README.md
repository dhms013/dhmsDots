# Monitor panel

Display bar widget (`dhms.monitor`, category System) for brightness, text size, monitor scaling, and mirroring.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.monitor`, kinds `["bar-widget"]`, entry `barWidget: Panel.qml`, category System |
| `Panel.qml` | brightness/text-size sliders, scale presets, mirror toggle, display rows, wheel/keyboard cursor, IPC `brightness(percent)` |
| `Model.js` | pure scale preset filtering, brightness clamping/normalizing, and mood-name labels |

## Live config

Stowed to `~/.config/shell/plugins/panels/monitor/`. First-party/disabled-plugin rules apply; add it to `bar.layout.<section>` in `~/.config/shell/shell.json` to show the chip. No settings form.

## Integration

Brightness writes go through `dhms-brightness-display --no-osd --monitor <name> <percent>%` with a debounce; OSD for manual wheel changes comes from `dhms-shell osd show`. Scale presets call `dhms-hyprland-monitor-scaling <scale>`, and current values are read back from Hyprland monitor state. `manageIpc: false` lets the panel own the `dhms.monitor` IPC target.

**Mirror displays** appears below Scale when two or more displays are connected and at least one is external. The built-in display is the source when present; otherwise, the earliest connected display is the source. The Hyprland monitor module clears mirroring on a connection change, even with the panel closed.

## Generated state

No files owned here. Brightness, scale, and mirroring are live hardware and compositor state, refreshed periodically or after external changes.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
