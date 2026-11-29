# Sakura

Dark sakura palette: `#0d0509` base, warm foreground, `#E85F6F` accent. Also
carries a standalone Vim colorscheme.

## Contents
`colors.toml`, `btop.theme`, `icons.theme`, `hyprland.conf`, `neovim.lua`,
`preview.png`, [backgrounds/](backgrounds/README.md) (six stills),
[sakura.nvim/](sakura.nvim/README.md) (Vim colorscheme source).

## Live config
`stow themes` installs the source at `~/.config/themes/themeLists/sakura/`;
`theme-set sakura` copies it into gitignored `current/theme/`. Shipped files
such as `btop.theme` and `neovim.lua` override their renders from
[../../themed/](../../themed/README.md); the snapshot feeds the consumers in
the [themes root](../../README.md). `sakura.nvim/` is copied along but not
linked into nvim: the live theme comes from `neovim.lua`.

## Integration
`theme-template` infers mode from `colors.toml`, sets `current/background` from
the first wallpaper, and pushes colors to the shell.

## Generated state
`current/`, `theme`, `theme.name`, and picker previews are generated/gitignored.
Edit sources here or `.tpl` files in `../../themed/`; never edit `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
