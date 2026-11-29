# 💤 LazyVim

A starter template for [LazyVim](https://github.com/LazyVim/LazyVim).
Refer to the [documentation](https://lazyvim.github.io/installation) to get started.

This checkout is the dhms Neovim config: LazyVim plus local overrides, a set of
installed colorscheme plugins, and live theme hooks. `lua/` and `plugin/` are
the sources; `lazy-lock.json` and `lua/plugins/theme.lua` are generated.

## Contents

| Path | Role |
| --- | --- |
| `init.lua` | requires `config.lazy`, disables swap files |
| `lazyvim.json` | enabled LazyVim extras, install version 8 |
| [`lua/`](lua/README.md) | bootstrap, options, keymaps, plugin specs |
| [`plugin/`](plugin/README.md) | runtime startup scripts |
| `.neoconf.json` | enables neodev/neoconf library and lua_ls integration |
| `stylua.toml` | 2-space, 120-column Lua formatting |
| `.gitignore` | upstream ignores (`tt.*`, `*.log`, `data`, …) |
| `LICENSE` | upstream starter-template license |
| `lazy-lock.json` | generated pin file (ignored at repo root) |

Local options: relative numbers off, autoformat on, `DejaVuSansMono:7.5`,
`scrolloff = 999`, wrap on. Keymaps: `w!!` in command mode writes via
`sudo tee`; `<C-LeftMouse>` jumps to LSP definition. `lua/config/autocmds.lua`
is an empty template.

## Live config

`packages/scripts/dotfiles.sh` stows `nvim`:
`nvim/.config/nvim/...` → `~/.config/nvim/...`. The whole `~/.config/nvim`
directory is a stow link into this package, so generated files appear in this
working tree and are excluded from git.

## Integration

- [`lua/config/lazy.lua`](lua/config/lazy.lua) imports LazyVim first, then
  `lua/plugins/`, so local specs override upstream.
- [`lua/plugins/theme-hotreload.lua`](lua/plugins/theme-hotreload.lua) watches
  `~/.cache/dhms/nvim-live/preview.json` and re-applies the active colorscheme
  on `User LazyReload`; the reloader stats the `theme.lua` symlink target.
- `:ThemeStats` / `:ThemeStats full` (from `lua/plugins/theme-stat.lua`) report
  installed/missing themes and disk usage from `lua/plugins/all-themes.lua`.
- `bin/dhms-theme-live` writes the preview palette; theme selection goes through
  `packages/scripts/theme.sh` and `bin/theme-template`.

## Generated state

| Artifact | Produced by | Note |
| --- | --- | --- |
| `lazy-lock.json` | lazy.nvim | plugin pins; ignored in root `.gitignore` |
| `lua/plugins/theme.lua` | installer/theme hooks | symlink to `~/.cache/dhms/nvim-live/neovim.lua`; never edit |
| `~/.cache/dhms/nvim-live/neovim.lua` | `theme.sh`, `theme-template`, image picker | committed theme spec copied to a stable path for hot reload |
| `~/.cache/dhms/nvim-live/preview.json` | `dhms-theme-live` | transient palette overlay; removed on restore/commit |

A fresh checkout before the installer has run has no `theme.lua` target, so
Neovim reports a missing spec until `theme.sh` creates it.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
