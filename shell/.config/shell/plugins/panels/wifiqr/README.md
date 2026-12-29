# Wi-Fi QR panel

Standalone panel (`dhms.wifiqr`, kind `panel`) that renders the connected network as a scannable QR code.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.wifiqr`, entry `panel: Panel.qml` |
| `Panel.qml` | runs `dhms-network-qr --meta [iface]`, renders the matrix, password reveal toggle, layer namespace `dhms-network-qr` |
| `Model.js` | pure parser for the `<meta|matrix>` output: meta line carries iface/security/ssid, remaining lines are the square 0/1 matrix |

## Live config

Stowed to `~/.config/shell/plugins/panels/wifiqr/`. First-party panels load on summon; no `shell.json` entry is needed. Payload is `{"iface":"wlan0","ssid":"MyWifi"}`; omitting `iface` auto-detects the connected network.

## Integration

Opened from the network panel's share action or `dhms-shell shell summon dhms.wifiqr '<payload>'`. `dhms-network-qr` reads the real NetworkManager connection, so SSID/password handling stays in the existing helper; the password reveal reads it with `dhms-network-password <iface>`. Dismissal calls `shell.hide("dhms.wifiqr")`.

## Generated state

None. QR matrix and credentials stay in memory for the panel's lifetime.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
