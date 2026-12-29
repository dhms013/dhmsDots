# OSD

On-screen display plugin (`dhms.osd`, kind `panel`) for volume, brightness, and generic progress/status overlays driven by `dhms-shell osd`.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.osd`, kinds `["panel"]`, `keepLoaded: true`, entry `Osd.qml` |
| `Osd.qml` | card centered near the bottom edge with icon, message, value/max, progress bar, and timed auto-close; `osd` IPC target (`show`, `close`, `state`, `ping`) |
| `OsdModel.js` | pure clamping and icon/state normalization for incoming payloads |

## Live config

Stowed to `~/.config/shell/plugins/osd/`. First-party panels load on summon unless `keepLoaded` keeps them mounted; `keepLoaded` here avoids a cold window on the first volume press. No `shell.json` entry is needed; disabling records `dhms.osd` in `disabledPlugins[]`.

## Integration

`dhms-shell osd show '<json>'` routes through the IPC target; payload fields are `icon`, `message`, `value`, `max`, `progressText`, and `duration` (ms, default 1200; 0 keeps it open). A `message` replaces the progress bar. Volume/brightness keybindings in `hypr/.config/hypr/keybindings.lua` call `dhms-audio-*` and `dhms-brightness-*`, which in turn emit these payloads through `dhms-osd`; the app library shows its launch status the same way. The audio and monitor panels and the media service use `shell.summon("dhms.osd", ...)`. Styling comes from `Colors.popups.*` and `qs.Ui.BorderSurface`.

## Generated state

None. Timers and the last payload live only in memory; closing clears the overlay.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
