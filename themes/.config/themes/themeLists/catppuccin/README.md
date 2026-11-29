# Catppuccin

Dark Catppuccin Mocha: `#1e1e2e` base, `#cdd6f4` foreground, `#89b4fa` accent.
This is a source theme, not live config.

## Contents
`colors.toml`, `btop.theme`, `icons.theme`, `vscode.json`, `preview.png`,
[backgrounds/](backgrounds/README.md) (six stills).

## Live config
`stow themes` installs the source at
`~/.config/themes/themeLists/catppuccin/`; `theme-set catppuccin` copies it to
gitignored `current/theme/`. `btop.theme` overrides the template; other
consumer files are rendered from [../../themed/](../../themed/README.md), while
`icons.theme` and `vscode.json` are copied as assets (`vscode-theme.json` is
still generated). The snapshot feeds the links listed in the
[themes root](../../README.md): btop, terminals, Hyprland, shell, nvim,
starship, and browser.

## Integration
`theme-template` resolves `colors.toml`, picks the first wallpaper into
`current/background`, and pushes colors to shell/nvim/browser; the picker uses
`preview.png`.

## Generated state
`current/`, `theme`, `theme.name`, and picker previews are generated/gitignored.
Edit sources here or `.tpl` files in `../../themed/`; never edit `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
