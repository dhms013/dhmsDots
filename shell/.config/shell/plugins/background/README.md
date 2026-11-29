# Background

First-party wallpaper service (`dhms.background`, kind `service`) that renders the desktop and cross-fades between images from inside `dhms-shell`.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.background`, kinds `["service"]`, service entry point `Background.qml` |
| `Background.qml` | resolves `~/.config/themes/current/background` with `readlink -f`, draws old/incoming layers, and owns the `background` IPC target |

IPC methods: `refresh`, `set`, `setInstant`, `transition`, and `themeTransition(paths + base64 theme payloads)`.

## Live config

Stowed to `~/.config/shell/plugins/background/`. First-party services mount at startup and need no `shell.json` entry; disabling a service records its id in `disabledPlugins[]`. The wallpaper symlink itself is generated output under `~/.config/themes/current/`, not a stowed file.

## Integration

`dhms-shell background ...` forwards to the target. Theme switching calls `themeTransition` so the new wallpaper reveal and `shell applyTheme` colors land together; `Colors`/`Style` are updated at reveal time with a fallback timer. Right-click-style hooks summon `dhms.image-picker` and the menu's `setup.themes` row. `SUPER+CTRL+SPACE` and `SUPER+CTRL+SHIFT+SPACE` in `hypr/.config/hypr/keybindings.lua` open those pickers.

## Generated state

`~/.config/themes/current/background` symlink; in-memory image versions and pending theme payloads. A plain `background-set` swap is picked up by the watched symlink, which re-arms after each replacement.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
