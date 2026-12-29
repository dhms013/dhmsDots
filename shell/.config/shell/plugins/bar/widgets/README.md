# Bar widgets

Simple first-party bar widgets. Each QML file has a sibling `*.manifest.json` with `id`, `kinds: ["bar-widget"]`, a `barWidget` entry point, and display metadata; the richer popup widgets live in `../panels/`.

## Contents

| id | Files | What it does |
|---|---|---|
| `dhms.active-window` | `ActiveWindow.qml` + manifest | focused window title; hidden when empty and on vertical bars |
| `dhms.indicators` | `Indicators.qml` + manifest, `../indicators/` | loads state indicators by id; `allowMultiple: true`, settings `items`/`alwaysShow` |
| `dhms.keyboard-layout` | `KeyboardLayout.qml`, `KeyboardLayoutModel.js` + manifest | xkb layout from `hyprctl -j devices`; click cycles with `hyprctl switchxkblayout` |
| `dhms.microphone` | `Microphone.qml` + manifest | Pipewire source state and mute toggle; middle-click toggles `dhms.audio` |
| `dhms.network-speed` | `NetworkSpeed.qml` + manifest | live up/down throughput from `dhms-network-status --verbose`, every 1s; hover shows session totals; hidden on vertical bars |
| `dhms.spacer` | `Spacer.qml` + manifest | configurable blank space (`size`); `allowMultiple: true` |
| `dhms.system-monitor` | `SystemMonitor.qml` + manifest | CPU and physical RAM usage from `/proc`, every 1s; hover shows per-core load and swap; left-click btop; hidden on vertical bars |
| `dhms.system-update` | `SystemUpdate.qml` + manifest | `pkg-update --plan` indicator; checks at login, after unlock and every 6h, retrying every 30s until it succeeds; IPC `dhms.system-update` `refresh`/`clear` |
| `dhms.tray` | `Tray.qml`, `TrayModel.js` + manifest | StatusNotifier items with hover drawer and manage menu |
| `dhms.workspaces` | `Workspaces.qml` + manifest | Hyprland workspace switcher |

## Live config

Stowed to `~/.config/shell/plugins/bar/widgets/`. Manifest ids are namespaced and appear as entries in `bar.layout.<section>` of `~/.config/shell/shell.json`; inline keys are the widget settings. Enable, place, and move them with `dhms plugin enable`, `dhms-shell shell putBarWidget`, and `moveBarWidget`. Manifests with `dhms.clonePaths` (Indicators, KeyboardLayout, Tray) copy their local dependencies into a cloned plugin.

## Integration

`shell.qml` mirrors every enabled `bar-widget` manifest into `services/BarWidgetRegistry.qml`, which the bar consumes. Widgets extend `qs.Ui.BarWidget` and receive `bar`, `moduleName`, `settings`; `broadcast()` runs a method on every monitor's copy of the widget. Hyprland binds open the popup peers with `dhms-shell shell toggle <id>`.

## Generated state

No persisted files here. Pollers (system monitor, network speed, update check, keyboard layout) keep samples in memory; layout changes persist in the user `shell.json`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
