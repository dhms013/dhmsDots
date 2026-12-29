# Speed test panel

Standalone panel (`dhms.speedtest`, kind `panel`) with download and upload dials for internet throughput.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.speedtest`, entry `panel: Panel.qml` |
| `Panel.qml` | `qs.Ui.SpeedTestOverlay` wrapper, two dials in Mbps, optional `connection` payload for the title, layer namespace `dhms-network-speedtest` |

## Live config

Stowed to `~/.config/shell/plugins/panels/speedtest/`. First-party panels load on summon; no `shell.json` entry is needed. Summon with `dhms-shell shell summon dhms.speedtest '{"connection":"MyWifi"}'`; without `connection` the panel looks the name up with `dhms-network-status`.

## Integration

`dhms-network-speedtest <down|up>` picks the active interface and streams progress; the panel stops each phase after 5s; dismissal calls `shell.hide("dhms.speedtest")`. The network panel's speed-test button uses the same summon path. Styling is shared with `../disk-speedtest/` through `../../../Ui/SpeedTestOverlay.qml`.

## Generated state

None. Results are ephemeral and live only for the panel's lifetime.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
