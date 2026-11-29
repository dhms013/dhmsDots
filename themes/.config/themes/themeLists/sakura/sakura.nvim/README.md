# Sakura Vim colorscheme

`sakura.nvim/` is a bundled Vim colorscheme source shipped with the
[Sakura theme](../README.md), not the generated nvim theme.

## Contents
```text
sakura.nvim/
  colors/sakura.vim
```

## Live config
`stow themes` installs this dir at
`~/.config/themes/themeLists/sakura/sakura.nvim/`; `theme-set sakura` copies it
into gitignored `current/theme/sakura.nvim/`. No consumer links to it: nvim
loads `neovim.lua` through the live cache path described in the
[themes root](../../../README.md). Manual use needs this dir on `runtimepath`
plus `:colorscheme sakura`.

## Integration
`theme-template` copies static theme files but does not render this
colorscheme; the renderer's palette comes from the parent `colors.toml`.

## Generated state
The Vim script is source; the `current/theme/sakura.nvim/` copy is generated and
gitignored. Edit here, never in `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
