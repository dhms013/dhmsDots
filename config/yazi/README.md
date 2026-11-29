# yazi

Terminal file manager settings. Hidden files are visible, sizes are shown, and `R` opens a trash menu backed by a vendored plugin.

## Contents

| Path | Role |
|------|------|
| `yazi.toml` | `show_hidden=true`, pane ratio `[1,3,5]`, `linemode="size"`, `sort_by="natural"` |
| `keymap.toml` | `[mgr] prepend_keymap`: `R` runs `plugin recycle-bin` (array form; do not mix with `[[mgr.prepend_keymap]]`) |
| `init.lua` | `require("recycle-bin"):setup()` with default options |
| `package.toml` | Pins `uhs-robert/recycle-bin` at rev `fa68711`, hash `8714306b5cac6359edbacbf545fbd691`; no flavors |
| [`plugins/`](plugins/README.md) | Vendored `recycle-bin.yazi` source, license, and upstream README |

## Live config

```
config/yazi/yazi.toml     -> ~/.config/yazi/yazi.toml
config/yazi/keymap.toml   -> ~/.config/yazi/keymap.toml
config/yazi/init.lua      -> ~/.config/yazi/init.lua
config/yazi/package.toml  -> ~/.config/yazi/package.toml
config/yazi/plugins/      -> ~/.config/yazi/plugins/
```

All five come from [`dotfiles.sh`](../../packages/scripts/dotfiles.sh). `cp -R` overwrites files in place, removes nothing, and copies the plugin's third-party README into `~/.config/yazi/plugins/recycle-bin.yazi/` as well.

## Integration

- [`keybindings.lua`](../../hypr/.config/hypr/keybindings.lua) opens yazi as `uwsm-app -- foot -e yazi`; [`dhms-terminal-open`](../../bin/dhms-terminal-open) can open it in the focused terminal's directory.
- `package.toml` is Yazi's package manifest. [`pkgList`](../../packages/pkgList) includes `yazi` and `trash-cli`; the plugin shells out to `trash-list`, `trash-empty`, `trash-rm`, and `trash-restore`.
- `init.lua` registers the plugin with no arguments, so it discovers trash directories via `trash-list --trash-dirs` and prompts if there is more than one.

## Generated state

Yazi keeps runtime/state files outside this tree. The plugin caches its chosen trash directory in memory only and falls back to `/run/user/<uid>` when `XDG_RUNTIME_DIR` is unset; the actual trash lives in XDG data dirs such as `~/.local/share/Trash/`. A `ya pkg` update rewrites `package.toml` and can fetch a newer plugin than the vendored copy — keep the pin and the copied source in sync, and do not hand-edit generated package state.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
