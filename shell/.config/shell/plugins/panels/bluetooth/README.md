# Bluetooth panel

Bluetooth bar widget (`dhms.bluetooth`, category Network) with adapter power, device list, pairing, and audio-output switching.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.bluetooth`, kinds `["bar-widget"]`, entry `barWidget: Panel.qml`, category Network |
| `Panel.qml` | hero on/off toggle, connected/paired/available sections, discovery while open, pending-action labels, IPC target `dhms.bluetooth` |
| `Model.js` | pure device labels, address detection, sorted device lists, pending-action maps, and Pipewire sink matching |

The panel declares `manageIpc: false` so it owns the single allowed `IpcHandler`: `open`, `close`, `show`, `hide`, `toggle`, and `toggleBluetooth`.

## Live config

Stowed to `~/.config/shell/plugins/panels/bluetooth/`. First-party and disabled-by-`disabledPlugins[]` rules apply; add it to `bar.layout.<section>` in `~/.config/shell/shell.json` to display it. No settings form.

## Integration

`Quickshell.Bluetooth` supplies adapters/devices; all sequencing runs through `bin/dhms-bluetooth-device` (pair/connect/disconnect/forget) and `dhms-bluetooth-power` (on/off, remembered across reboots). On connect it can move the default Pipewire sink to that device. Right-click on the bar chip or `b` in the open panel toggles Bluetooth directly; `dhms-shell shell toggle dhms.bluetooth` opens the panel.

## Generated state

None here. BlueZ pairing/discovery state is system state; pending UI actions stay in memory.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
