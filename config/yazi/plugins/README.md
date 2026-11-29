# yazi plugins

One vendored third-party plugin: `recycle-bin.yazi`, a wrapper around `trash-cli` that adds a trash menu to yazi.

## Contents

| Path | Role |
|------|------|
| `recycle-bin.yazi/main.lua` | Plugin source: open trash, restore, delete, empty, and empty-by-days actions with confirmation dialogs |
| `recycle-bin.yazi/LICENSE` | Upstream license |
| `recycle-bin.yazi/README.md` | Upstream documentation — third-party file, do not edit |

## Live config

`config/yazi/plugins/` → `~/.config/yazi/plugins/` via [`dotfiles.sh`](../../../packages/scripts/dotfiles.sh). The plugin lands at `~/.config/yazi/plugins/recycle-bin.yazi/`, exactly where [`init.lua`](../README.md) can `require("recycle-bin")` and `keymap.toml` can run `plugin recycle-bin`. There is no backup of the destination.

## Integration

`R` in yazi opens the plugin's menu (`o` open, `r` restore, `d` delete, `e` empty, `D` empty by days). [`package.toml`](../README.md) pins the upstream revision and hash, and [`pkgList`](../../../packages/pkgList) supplies `trash-cli`. Hyprland reaches yazi through [`keybindings.lua`](../../../hypr/.config/hypr/keybindings.lua).

## Generated state

No generated files are shipped. The plugin resolves its trash directory with `trash-list --trash-dirs` and caches the choice per session; it exports `XDG_RUNTIME_DIR` to child commands with a `/run/user/<uid>` fallback. Trash contents live in XDG data dirs, not here. Because this is upstream code copied verbatim, `cp -R` overwrites local patches on reinstall; change the parent config files instead.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
