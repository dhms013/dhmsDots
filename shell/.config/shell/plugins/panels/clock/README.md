# Clock panel

Date/time bar widget (`dhms.clock`, category Time) plus a calendar panel. Both parts are deliberately driven from the same `shell.json` entry so the label does not drift after a restart.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.clock`, kinds `["bar-widget"]`, entry `barWidget: BarWidget.qml`, category Time |
| `BarWidget.qml` | time label with format ring, seconds tick only when needed, IPC target `dhms.clock` (`refresh`, `cycleFormat`, `toggleWeekStart`, and open/close/toggle) |
| `Panel.qml` | month calendar with ISO-week column, today marker, month/year stepping by key or wheel, year progress bar, optional life bar |
| `Model.js` | pure date math, label format ring/next-format, `ww` ISO-week substitution, week start, year and life progress |
| `WallClock.qml` | timer that fires on each minute or second boundary; used by the label and the calendar |

## Live config

Stowed to `~/.config/shell/plugins/panels/clock/`. Add it to `bar.layout.<section>` in `~/.config/shell/shell.json`; inline keys `format`, `formatAlt`, `verticalFormat`, `verticalFormatAlt`, `weekStartDay`, `birthYear`, and `lifeExpectancy` are the settings. Right-click cycles the label and writes the next value back with `shell.updateEntryInline("dhms.clock", ...)`.

## Integration

Left-click opens the calendar popup; middle-click runs `dhms-floating-terminal setup-timezone`. The widget passes its `settings` object to the panel, so both read and write the same entry. `Model.js` supplies the date helpers, `qs.Ui` the panel styling.

## Generated state

No file owned here; the only persisted values are the inline settings in user `~/.config/shell/shell.json`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
