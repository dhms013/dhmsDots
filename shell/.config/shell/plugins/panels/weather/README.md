# Weather panel

Weather bar widget (`dhms.weather`, category Info) with a detail popup and editable location.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.weather`, kinds `["bar-widget"]`, entry `barWidget: BarWidget.qml`, category Info, `settingsForm: weatherSettings` |
| `BarWidget.qml` | compact temperature/condition pill; left-click opens the panel, IPC `open`/`close`/`opened` is forwarded to it |
| `Panel.qml` | current conditions, forecast, and location editor; fetches `wttr.in/<query>?format=j1` and Open-Meteo geocoding suggestions |
| `Model.js` | pure wttr query building, location commit, geocoding parsing, and report helpers |

## Live config

Stowed to `~/.config/shell/plugins/panels/weather/`. Standard first-party rules apply; add it to `bar.layout.<section>` in `~/.config/shell/shell.json`, with inline `weatherSettings` keys shown in the plugin settings UI. Missing location means IP auto-detection.

## Integration

`dhms-weather-location` owns the location file: `--set <name> [<lat,lon>]`, `--clear`. `Panel.qml` writes through it and watches the file for external edits. `dhms-shell shell toggle dhms.weather` opens the popup from the bar; network fetches use `curl`.

## Generated state

`~/.local/state/dhms/settings/weather.json` holds `{name, latitude, longitude}`; report data and geocoding suggestions are transient.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
