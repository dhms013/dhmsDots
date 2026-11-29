# Clock panel

Date/time bar widget (`dhms.clock`, category Time) plus a calendar panel. Both parts are deliberately driven from the same `shell.json` entry so the label does not drift after a restart.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.clock`, kinds `["bar-widget"]`, entry `barWidget: BarWidget.qml`, category Time |
| `BarWidget.qml` | time label with format ring, seconds tick only when needed, IPC `cycleFormat()` |
| `Panel.qml` | month calendar with ISO-week column, today marker, keyboard cursor |
| `Model.js` | pure date math, label format ring/next-format, `ww` ISO-week substitution, Monday-based helpers |

## Live config

Stowed to `~/.config/shell/plugins/panels/clock/`. Add it to `bar.layout.<section>` in `~/.config/shell/shell.json`; inline keys such as `format`, `verticalFormat`, and `formatAlt` are the settings. Right-click cycles the label and writes the next value back with `shell.updateEntryInline("dhms.clock", ...)`.

## Integration

Left-click opens the calendar popup; middle-click runs `dhms-floating-terminal setup-timezone`. The panel reads the bar's `settings` object so month navigation and hover state never diverge from the stored format. `qs.Commons.Util` and `qs.Ui` supply date helpers and panel styling.

## Generated state

No file owned here; the only persisted value is the inline format in user `~/.config/shell/shell.json`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
