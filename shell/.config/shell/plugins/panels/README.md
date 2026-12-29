# Panels

First-party popup panels. Most are `bar-widget` plugins that pair a bar label with a `qs.Ui.Panel`; the speed-test and Wi-Fi QR panels are standalone `panel` plugins summoned by IPC or from the network panel.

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

Stowed to `~/.config/shell/plugins/panels/`. All are first-party and enabled unless their id appears in `disabledPlugins[]`. Bar-widget entries go into `bar.layout.<section>` of `~/.config/shell/shell.json` with inline settings; standalone panels are opened with `dhms-shell shell summon dhms.speedtest '{"connection":"..."}'`, `... dhms.disk-speedtest`, and `... dhms.wifiqr`.

## Integration

Each bar-widget entry is mirrored into `services/BarWidgetRegistry.qml`; a click toggles the panel directly, `dhms-shell shell toggle <id>` does the same from outside, and the bar's `activePopout` keeps one panel open at a time. Popups use `qs.Ui.Panel`, `PanelController`, `KeyboardPanel`, and `Colors.popups.*`; standalone panels close through `shell.hide(id)`. Helpers under `bin/` (audio, brightness, network, power, speedtest, weather) own the actual system actions.

## Generated state

Weather location (`~/.local/state/dhms/settings/weather.json`), clock format and calendar settings (inline in `shell.json`), power percentage toggle (inline), power profiles (`~/.local/state/dhms/powerprofiles/`), text size (`~/.config/dhms/shell.toml`), and transient test results live outside the stow tree. See each subdirectory README for details.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
