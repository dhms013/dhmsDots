# Retro 82

Dark retro palette: `#05182e` base, `#f6dcac` foreground, `#faa968` accent.
Ships its own Hyprland Lua colors instead of the rendered one.

## Contents
`colors.toml`, `btop.theme`, `hyprland.lua`, `icons.theme`, `neovim.lua`,
`preview.png`, [backgrounds/](backgrounds/README.md) (five stills).

## Live config
`stow themes` installs the source at `~/.config/themes/themeLists/retro-82/`;
`theme-set retro-82` copies it into gitignored `current/theme/`. The shipped
`btop.theme`, `hyprland.lua`, and `neovim.lua` win over outputs from
[../../themed/](../../themed/README.md); other files are rendered. Hyprland
loads `current/theme/hyprland.lua`; remaining consumers are listed in the
[themes root](../../README.md).

## Integration
`theme-template` derives shades from `colors.toml`, sets `current/background`
from the first wallpaper, and pushes colors to shell and browser.

## Generated state
`current/`, `theme`, `theme.name`, and picker previews are generated/gitignored.
Edit sources here or `.tpl` files in `../../themed/`; never edit `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
