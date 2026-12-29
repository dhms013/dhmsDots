# Neovim after-plugin highlights

`plugin/after/` runs after colorscheme plugins, so these `vim.api.nvim_set_hl`
calls win over theme defaults.

## Contents

| File | Role |
| --- | --- |
| `transparency.lua` | sets `bg = "none"` for core, which-key, Telescope, neo-tree/nvim-tree, and notify groups |

## Live config

`nvim/.config/nvim/plugin/after/transparency.lua` →
`~/.config/nvim/plugin/after/transparency.lua` via stow. It is sourced on
startup by Neovim's runtime path.

## Integration

`../lua/plugins/theme-hotreload.lua` re-sources this file after re-applying a
colorscheme on `User LazyReload`, so transparency survives theme changes.

## Generated state

None. Highlight group names are hardcoded; groups not listed here keep the
theme's background.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
