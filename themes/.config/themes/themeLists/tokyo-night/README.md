# Tokyo Night

Dark Tokyo Night palette: `#1a1b26` base, `#a9b1d6` foreground, `#7aa2f7`
accent. Most consumer files are generated.

## Contents
`colors.toml`, `btop.theme`, `icons.theme`, `keyboard.rgb`, `neovim.lua`,
`vscode.json`, `preview.png`, [backgrounds/](backgrounds/README.md) (six stills).

## Live config
`stow themes` installs the source at
`~/.config/themes/themeLists/tokyo-night/`; `theme-set tokyo-night` copies it
into gitignored `current/theme/`. `btop.theme` and `neovim.lua` override their
renders from [../../themed/](../../themed/README.md). The snapshot feeds the
btop symlink, terminal includes, Hyprland, shell, nvim, starship, and browser
as summarized in the [themes root](../../README.md).

## Integration
`theme-template` derives shades from `colors.toml`, sets `current/background`
from the first wallpaper, and pushes colors to the shell.

## Generated state
`current/`, `theme`, `theme.name`, and picker previews are generated/gitignored.
Edit sources here or `.tpl` files in `../../themed/`; never edit `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
