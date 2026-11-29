# Disk speed test

Standalone panel (`dhms.disk-speedtest`, kind `panel`) that shows live read and write dials while a disk benchmark runs.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.disk-speedtest`, description includes the summon command, entry `panel: Panel.qml` |
| `Panel.qml` | thin wrapper around `qs.Ui.SpeedTestOverlay` with write/read dials, streamed progress, cleanup, and layer namespace `dhms-disk-speedtest` |

## Live config

Stowed to `~/.config/shell/plugins/panels/disk-speedtest/`. First-party panels load on summon; no `shell.json` entry is needed. Disable with `disabledPlugins[]`. Summon with `dhms-shell shell summon dhms.disk-speedtest` (or the menu's setup row).

## Integration

`dhms-disk-speedtest` streams both phases on stdout; the last line of each phase settles the dial on the steady-state average. Dismissal routes through `shell.hide("dhms.disk-speedtest")` so the bar's open-panel state stays in sync. Styling comes from the shared `SpeedTestOverlay` in `../../Ui/`.

## Generated state

None. Results are ephemeral; any benchmark target files are managed entirely by the `dhms-disk-speedtest` script.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
