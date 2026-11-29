# Neovim Lua config

Two Lua trees: `config/` wires up lazy.nvim and user settings, `plugins/`
holds per-plugin specs. `init.lua` in the parent loads `config.lazy`.

## Contents

| Path | Role |
| --- | --- |
| [`config/`](config/README.md) | bootstrap, options, keymaps, autocmds |
| [`plugins/`](plugins/README.md) | LazyVim overrides, themes, hot-reload, `:ThemeStats` |

## Live config

`nvim/.config/nvim/lua/...` → `~/.config/nvim/lua/...` via the stowed `nvim`
package in `packages/scripts/dotfiles.sh`. Lua resolves `require("config.*")`
and `require("plugins.*")` from this directory.

## Integration

`lua/config/lazy.lua` imports `lazyvim.plugins` and then `plugins`, so every
spec in `plugins/` can override LazyVim defaults. Theme consumers read the
generated `plugins/theme.lua` symlink; see [`plugins/README.md`](plugins/README.md).

## Generated state

`plugins/theme.lua` is a generated symlink into `~/.cache/dhms/nvim-live`, not a
source file. Edit `themes/.config/themes/themeLists/<name>/neovim.lua` or the
template instead.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
