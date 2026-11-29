# dhms theme

The default theme: `#0a100c` base, `#a3bfae` foreground, `#00995c` accent.
`packages/scripts/theme.sh` selects it on a fresh install.

## Contents
`colors.toml`, `btop.theme`, `icons.theme`, `ghostty.conf`, `kitty.conf`,
`hyprland.conf`, `hyprland-preview-share-picker.css`, `neovim.lua`,
`starship.toml`, `preview.png`, [backgrounds/](backgrounds/README.md) (13 stills).

## Live config
`stow themes` installs the source at `~/.config/themes/themeLists/dhms/`;
`theme-set dhms` copies it into gitignored `current/theme/`. All shipped
consumer files override their renders from [../../themed/](../../themed/README.md);
`foot.ini`, `shell.toml`, `zen.css`, and `chromium.theme` are rendered. The
snapshot feeds btop, terminals, Hyprland, shell, nvim, starship, and browser as
listed in the [themes root](../../README.md).

## Integration
`theme-template` picks the first wallpaper into `current/background` and pushes
the palette to the shell; re-run `theme-set dhms` after source edits.

## Generated state
`current/`, `theme`, `theme.name`, and picker previews are generated/gitignored.
Edit sources here or `.tpl` files in `../../themed/`; never edit `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
