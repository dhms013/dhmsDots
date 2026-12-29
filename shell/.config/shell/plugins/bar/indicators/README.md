# Bar indicators

Small `BarIndicator` components loaded by filename from the `dhms.indicators` widget. Each one reports an `active` state and a click action.

## Contents

| File | What it tracks | Click action |
|---|---|---|
| `Dnd.qml` | `dhms.notifications` service `doNotDisturb` | toggles DND on the service |
| `ScreenRecording.qml` | `pgrep -f ^gpu-screen-recorder` on refresh, plus a 10s fallback poll | `screenrecord --stop-recording` when active, else menu `trigger.capture.screenrecord` |
| `StayAwake.qml` | `pgrep -x hypridle` (system hypridle, not a shell service; active when it is not running) on refresh, plus a 10s fallback poll | `toggle-idle`, then re-probes after 600ms |
| `Tailscale.qml` | `dhms-tailscale status` on refresh, plus a 15s fallback poll; custom dot-grid icon | `dhms-floating-terminal dhms-tailscale toggle` (sudo needs a TTY), then re-probes after 700ms |

## Live config

Stowed to `~/.config/shell/plugins/bar/indicators/`. `Indicators.qml` in `../widgets/` loads them as `Qt.resolvedUrl("../indicators/<id>.qml")`, where ids come from the widget's `items` setting in `bar.layout` of `~/.config/shell/shell.json`. Omitted or empty `items` means all indicators. The widget manifest declares `clonePaths` so `dhms plugin clone dhms.indicators` copies this directory along with the widget.

## Integration

The host injects `bar`, `moduleName`, `settings`, `indicatorBlock`, `indicatorHost`, and `activeOverride`; indicators listen for `refreshRequested`, which `dhms-shell -q dhms.indicators refresh` raises. `screenrecord`, `toggle-idle` and `dhms-tailscale` call it after changing state. Dnd reaches the notification service through `bar.shell.firstPartyServiceFor("dhms.notifications")`; the others only run existing `bin/` helpers.

## Generated state

None in this directory. Active states are held by `Indicators.qml` in memory.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
