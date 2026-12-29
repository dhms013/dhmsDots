# Network panel

Wi-Fi and connectivity bar widget (`dhms.network`, category Network) with throughput, ping, DNS, band, and QR/speed-test launchers.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.network`, kinds `["bar-widget"]`, entry `barWidget: Panel.qml`, category Network |
| `Panel.qml` | Wi-Fi list, connect/disconnect/forget flows, password and enterprise prompts, DNS/band selectors, throughput/ping samples, IPC target `dhms.network` |
| `Model.js` | pure status parsing, signal icons, header formatting, band parsing, throughput and ping sampling |

IPC methods include `open`, `close`, `show`, `hide`, `toggle`, `toggleNetwork`, `showQr`, and `speedTest`; `manageIpc: false` prevents the host from adding a second handler.

## Live config

Stowed to `~/.config/shell/plugins/panels/network/`. Standard first-party rules apply; add it to `bar.layout.<section>` in `~/.config/shell/shell.json` to show the chip. No settings form.

## Integration

Uses `Quickshell.Networking` (NetworkManager backend) for devices/networks and `dhms-network-status --verbose` for connection/throughput/ping data. `dhms-network-band` owns band state; `setup-dns` reads the DNS provider and, in a floating terminal, changes it. The QR and speed-test buttons summon `dhms.wifiqr` and `dhms.speedtest`. Enterprise Wi-Fi connects through `nmcli`. Status is polled every second while open; credentials are never persisted by the QML.

## Generated state

No files owned here. NetworkManager credentials, connection profiles, and sampled values are system/runtime state.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
