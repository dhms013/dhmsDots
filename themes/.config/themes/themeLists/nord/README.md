# Nord

Nord palette: `#2e3440` base, `#d8dee9` foreground, `#81a1c1` accent, with a
small set of static overrides.

## Contents
`colors.toml`, `btop.theme`, `icons.theme`, `neovim.lua`, `vscode.json`,
`preview.png`, [backgrounds/](backgrounds/README.md) (seven stills).

## Live config
`stow themes` installs the source at `~/.config/themes/themeLists/nord/`;
`theme-set nord` copies it into gitignored `current/theme/`. `btop.theme` and
`neovim.lua` replace their renders from [../../themed/](../../themed/README.md);
`vscode-theme.json` is generated separately. The snapshot feeds btop,
terminals, Hyprland, shell, nvim, starship, and browser via the links in the
[themes root](../../README.md).

## Integration
`theme-template` derives shades from `colors.toml`, picks the first wallpaper
into `current/background`, and pushes colors to the shell.

## Generated state
`current/`, `theme`, `theme.name`, and picker previews are generated/gitignored.
Edit sources here or `.tpl` files in `../../themed/`; never edit `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
