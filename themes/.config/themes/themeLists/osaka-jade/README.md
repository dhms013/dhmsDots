# Osaka Jade

Dark jade palette: `#111c18` base, `#c1c497` foreground, `#509475` accent.
Most consumer files come from the shared templates.

## Contents
`colors.toml`, `btop.theme`, `icons.theme`, `neovim.lua`, `vscode.json`,
`preview.png`, [backgrounds/](backgrounds/README.md) (three stills).

## Live config
`stow themes` installs the source at
`~/.config/themes/themeLists/osaka-jade/`; applying the theme copies it into
gitignored `current/theme/`. `btop.theme` and `neovim.lua` override their
renders from [../../themed/](../../themed/README.md). The snapshot feeds btop,
foot, Ghostty, Kitty, Hyprland, shell, nvim, starship, and browser through the
paths in the [themes root](../../README.md).

## Integration
`theme-template` renders missing configs, sets `current/background` from the
first wallpaper, and pushes colors to the shell.

## Generated state
`current/`, `theme`, `theme.name`, and picker previews are generated/gitignored.
Edit sources here or `.tpl` files in `../../themed/`; never edit `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
