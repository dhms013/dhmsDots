# Neovim plugin runtime

Neovim's `plugin/` directory is sourced at startup for plain Vimscript/Lua
scripts that are not lazy.nvim specs.

## Contents

| Path | Role |
| --- | --- |
| [`after/`](after/README.md) | highlight overrides applied after colorscheme setup |

## Live config

`nvim/.config/nvim/plugin/...` → `~/.config/nvim/plugin/...` via stow. Files
here run on every startup, independently of lazy.nvim.

## Integration

Put plugin specs in `../lua/plugins/`, not here. The one script in `after/` is
re-sourced by `theme-hotreload.lua` after a live colorscheme switch.

## Generated state

None.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
