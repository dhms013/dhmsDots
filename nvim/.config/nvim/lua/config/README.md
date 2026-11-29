# Neovim config bootstrap

These four files are the first Lua the editor runs. They set up lazy.nvim and
the small local overrides layered on top of LazyVim.

## Contents

| File | Role |
| --- | --- |
| `lazy.lua` | clones lazy.nvim if missing, imports LazyVim + `plugins`, disables netrw/tar/zip/tohtml/tutor/gzip; update checker on, no notify |
| `options.lua` | relativenumber off, autoformat on, `DejaVuSansMono:7.5`, `scrolloff = 999`, wrap on |
| `keymaps.lua` | `w!!` write via `sudo tee`; `<C-LeftMouse>` LSP definition |
| `autocmds.lua` | empty upstream template |

## Live config

`nvim/.config/nvim/lua/config/...` → `~/.config/nvim/lua/config/...` via stow.
`init.lua` calls `require("config.lazy")`; LazyVim loads the other three at
startup (`options.lua` before lazy.nvim, keymaps/autocmds on `VeryLazy`).

## Integration

Custom plugin specs come from `../plugins/`, and enabled LazyVim extras come
from `../../lazyvim.json`. `w!!` uses sudo from the shell; no helper in `bin/`
is involved.

## Generated state

None here. First startup clones lazy.nvim into `$XDG_DATA_HOME/nvim/lazy` if
absent, which needs network access.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
