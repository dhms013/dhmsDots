# Neovim plugin specs

Every Lua file here is auto-loaded by lazy.nvim after `lazyvim.plugins`, so
local specs add plugins or override LazyVim defaults. Theme switching and
`:ThemeStats` are wired from this directory.

## Contents

| File | Effect |
| --- | --- |
| `all-themes.lua` | 14 colorscheme plugins, lazy, priority 1000, installed but not applied |
| `alpha.lua` | custom dashboard logo |
| `blink.lua` | `super-tab` completion; `<CR>` falls back |
| `colorizer.lua` | css/scss/html/lua color highlighting in virtualtext mode |
| `disable-news-alert.lua` | suppresses LazyVim and Neovim news |
| `example.lua` | inert upstream reference (`if true then return {} end`) |
| `formating.lua` | conform.nvim `qmlformat` for QML (filename spelling is intentional) |
| `neo-tree.lua` | shows dotfiles and gitignored files |
| `render-markdown.lua` | `render-markdown.nvim` for Markdown buffers |
| `snacks-animated-scrolling-off.lua` | sets `scroll.enabled = true` despite the filename |
| `sudo.lua` | `vim-suda` with `suda_smart_edit = 1` |
| `theme-hotreload.lua` | preview palette timer + `User LazyReload` colorscheme re-apply |
| `theme-stat.lua` | `:ThemeStats` / `:ThemeStats full` report |
| `theme.lua` | generated symlink to the live colorscheme spec (ignored) |

`theme-hotreload.lua` polls `~/.cache/dhms/nvim-live/preview.json` every 250 ms
and overlays a fixed set of highlight groups; an empty or missing file restores
the originals. `theme-stat.lua` reads `all-themes.lua` via `dofile` and reports
installed/missing plugins and disk usage in a floating window (`q` closes,
`r` refreshes).

## Live config

`nvim/.config/nvim/lua/plugins/...` → `~/.config/nvim/lua/plugins/...` via stow.
Lazy reloads spec files automatically; the reloader watches `theme.lua` through
its symlink target, which is why the live path must stay stable.

## Integration

- Active colors come from `themes/.config/themes/themeLists/<name>/neovim.lua`,
  or `themed/neovim.lua.tpl` when the theme ships none,
  copied to the live path by `packages/scripts/theme.sh` and `bin/theme-template`.
- `bin/dhms-theme-live` publishes `preview.json`; the shell image picker calls
  it while hovering.
- The same helper repaints foot, Kitty, Ghostty, and herdr, so Neovim, terminal, and shell preview
  together.

## Generated state

| Artifact | Note |
| --- | --- |
| `theme.lua` | symlink to `~/.cache/dhms/nvim-live/neovim.lua`; never hand-edit |
| `~/.cache/dhms/nvim-live/preview.json` | transient preview palette, removed by restore/commit |
| `../../lazy-lock.json` | lazy.nvim pin file, ignored at repo root |

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
