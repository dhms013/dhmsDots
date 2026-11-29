# Sakura Vim colors

`colors/` holds the hand-maintained Vim colorscheme definition bundled with
the [Sakura theme](../../README.md), not rendered output.

## Contents
`sakura.vim` — dark Vim/Neovim colorscheme (`g:colors_name = "sakura"`) with
ANSI 0-15 and terminal colors.

## Live config
`stow themes` installs this at
`~/.config/themes/themeLists/sakura/sakura.nvim/colors/`; applying the theme
copies it into gitignored `current/theme/sakura.nvim/colors/`. Nothing in the
stowed nvim config points here: live colors come from `current/theme/neovim.lua`
via the cache symlink. Manual use needs the parent `sakura.nvim/` on
`runtimepath` and `:colorscheme sakura`.

## Integration
`theme-template` renders nvim config from `colors.toml` and `themed/*.tpl`;
this Vim script is an independent source and does not feed those files.

## Generated state
`sakura.vim` is source; the `current/theme/` copy is generated and gitignored.
Edit here, never the generated copy.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
