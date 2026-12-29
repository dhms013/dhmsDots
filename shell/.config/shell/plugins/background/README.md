# Background

First-party wallpaper service (`dhms.background`, kind `service`) that renders the desktop and reveals new images with a slanted wipe from inside `dhms-shell`.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.background`, kinds `["service"]`, service entry point `Background.qml` |
| `Background.qml` | resolves `~/.config/themes/current/background` with `readlink -f`, draws old/incoming layers, and owns the `background` IPC target |

IPC methods: `refresh`, `set`, `setInstant`, `transition`, and `themeTransition <fromPath> <path> <finalPath> <colorsB64> <shellB64>`.

## Live config

Stowed to `~/.config/shell/plugins/background/`. First-party services mount at startup and need no `shell.json` entry; disabling a service records its id in `disabledPlugins[]`. The wallpaper symlink itself is generated output under `~/.config/themes/current/`, not a stowed file.

## Integration

`dhms-shell background ...` forwards to the target. `background-set` and theme switching (`theme-template`) call `set`; theme colors arrive separately through `shell applyTheme`. `themeTransition` takes both in one call and updates `Colors`/`Style` when the reveal starts, with a 300ms fallback timer. Double-left-click on the desktop summons `dhms.image-picker`; double-right-click opens the theme picker (`dhms-theme-switcher`) and applies the choice. In `hypr/.config/hypr/keybindings.lua`, `SUPER+CTRL+SPACE` toggles the image picker and `SUPER+CTRL+SHIFT+SPACE` runs `dhms-theme-switcher`.

## Generated state

`~/.config/themes/current/background` symlink; in-memory image versions and pending theme payloads. A plain `background-set` swap is picked up by the watched symlink, which re-arms after each replacement.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
