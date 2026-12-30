# Hyprland

Hyprland's config is Lua: `hyprland.lua` is the entry point for the `hl` API
modules. Two classic `.conf` files handle idle behavior and portals; this
package does not ship a `hyprland.conf`.

## Contents

| File | Role |
|------|------|
| `hyprland.lua` | Entry point; prepends generated-theme Lua and repo dirs to `package.path`, requires the modules below, then conditionally requires a generated theme module |
| `autostart.lua` | On `hyprland.start`: hypridle, primary-selection clipboard, one Quickshell process, dbus env, power profiles, fcitx5 |
| `envs.lua` | Wayland/Qt/Electron env vars, NVIDIA ones only while the `nvidia_drm` driver is loaded, optional generated `gum_env`, xwayland and ecosystem settings; uses `paths.lua` |
| `input.lua` | `us` layout with `altwin:swap_alt_win,caps:swapescape`, 3-finger workspace swipe, device tweaks |
| `keybindings.lua` | Shell IPC menus, apps, window management, raw-keycode resize/workspaces, universal clipboard, media/brightness, screenshots |
| `looknfeel.lua` | Gaps, borders, shadows, opacity, dwindle/scrolling, bezier curves, animations |
| `monitors.lua` | HDMI-A-1 / DP-2 / eDP-1 placement; detects a laptop panel through `/sys/class/drm/card*-eDP-1/status` |
| `monitor-mirror.lua` | Turns mirroring on and off and restores the layout when monitors change; required by `monitors.lua` |
| `windows.lua` | Window rules for opacity, floating tools, the terminal tag, the `noidle` tag (keeps the screen awake; `dhms-update` sets it), and misc settings |
| `paths.lua` | `home`, `confPath` (`XDG_CONFIG_HOME` aware), `dhmsDots` |
| `require_all.lua` | `find`-based Lua module loader with optional reload; helper, unused by the entry point |
| `hypridle.conf` | Lock, keyboard-backlight, screen-off and suspend listeners calling `dhms-lock`, `setup-screen`, `brightnessctl`, `dhms-system-wake --resume` |
| `xdph.conf` | Portal screencast settings and the custom picker binary |
| `.luarc.json` | Lua language server stubs from `/usr/share/hypr/stubs` plus the `hl` global |

## Live config

```
hypr/.config/hypr/keybindings.lua -> ~/.config/hypr/keybindings.lua
hypr/.config/hypr/hypridle.conf   -> ~/.config/hypr/hypridle.conf
```

The whole directory is one stowed symlink; edits are live after `hyprctl
reload` (or `theme-set`, which reloads).

## Integration

- Apps launch via `uwsm-app --` or `dhms-*` helpers, except Discord and Telegram, which start directly; `SUPER+RETURN` uses [`dhms-terminal-open`](../../../bin/dhms-terminal-open) (foot).
- Menus and panels are shell IPC, e.g. `dhms-shell shell toggle dhms.menu
  '{"menu":"root"}'`; other binds call `theme-set`, `dhms-lock`, `screenshot`,
  `screenrecord`, `dhms-audio-*`, and `dhms-brightness-display`.
- [`dhms-menu-keybinds`](../../../bin/dhms-menu-keybinds) re-executes `hyprland.lua`
  in a stub Lua VM to list binds. [`dhms-hyprland-monitor-scaling`](../../../bin/dhms-hyprland-monitor-scaling)
  can sed-edit `monitors.lua`, but only when it still matches the older generic
  catch-all monitor block; this checkout uses named outputs.
- `xdph.conf` delegates screen sharing to
  [hyprland-preview-share-picker](../../../hyprland-preview-share-picker/.config/hyprland-preview-share-picker/README.md);
  autostart launches the [shell](../../../shell/.config/shell/README.md).
- mainMod is SUPER (physically swapped with ALT): do not "fix" bind spelling.
  `code:10`–`code:19` (workspaces) and `code:20` / `code:21` (resize, move workspace
  to another monitor) are raw keycodes used deliberately so these binds survive keyboard-layout changes.

## Generated state

`hyprland.lua` puts `~/.config/themes/current/theme/?.lua` ahead of the repo
directory, so a generated `hyprland.lua` is required when present;
`theme-template` renders it from
[`themed/hyprland.lua.tpl`](../../../themes/.config/themes/themed/hyprland.lua.tpl).
`envs.lua` loads the generated `gum_env.lua` only if that file exists. Programs
keep the values they started with, so [`bin/gum`](../../../bin/gum) reads the file
again on every call.
`hypr/.config/hypr/shaders/` is gitignored space for generated shaders; none are
shipped here. Edit templates or theme sources, never generated output.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
