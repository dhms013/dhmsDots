# Panels

First-party popup panels. Most are `bar-widget` plugins that pair a bar label with a `qs.Ui.Panel`; the speed-test panels are standalone `panel` plugins summoned by IPC or by the menu.

## Contents

| Directory | id | Kind | Entry point |
|---|---|---|---|
| `audio/` | `dhms.audio` | bar-widget | `Panel.qml` (category Audio) |
| `bluetooth/` | `dhms.bluetooth` | bar-widget | `Panel.qml` (category Network) |
| `clock/` | `dhms.clock` | bar-widget | `BarWidget.qml` (category Time) |
| `disk-speedtest/` | `dhms.disk-speedtest` | panel | `Panel.qml` |
| `monitor/` | `dhms.monitor` | bar-widget | `Panel.qml` (category System) |
| `network/` | `dhms.network` | bar-widget | `Panel.qml` (category Network) |
| `power/` | `dhms.power` | bar-widget | `Panel.qml` (category System) |
| `speedtest/` | `dhms.speedtest` | panel | `Panel.qml` |
| `weather/` | `dhms.weather` | bar-widget | `BarWidget.qml` (category Info, `settingsForm: weatherSettings`) |
| `wifiqr/` | `dhms.wifiqr` | panel | `Panel.qml` |

## Live config

Stowed to `~/.config/shell/plugins/panels/`. All are first-party and enabled unless their id appears in `disabledPlugins[]`. Bar-widget entries go into `bar.layout.<section>` of `~/.config/shell/shell.json` with inline settings; standalone panels are opened with `dhms-shell shell summon dhms.speedtest '{"iface":"..."}'` and `... dhms.disk-speedtest`.

## Integration

Each bar-widget entry is mirrored into `services/BarWidgetRegistry.qml`; click/tap forwards to `dhms-shell shell toggle <id>`, and the bar tracks the open panel id for exclusivity. Popups use `qs.Ui.Panel`, `PanelController`, and `Colors.menu.*`, and close through `shell.hide(id)`. Helpers under `bin/` (audio, brightness, network, power, speedtest, weather) own the actual system actions.

## Generated state

Weather location (`~/.local/state/dhms/settings/weather.json`), clock format (inline in `shell.json`), power percentage toggle (inline), and transient test results live outside the stow tree. See each subdirectory README for details.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
