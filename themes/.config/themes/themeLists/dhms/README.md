# dhms theme

The default theme: [OmaLED](../omaled/README.md)'s palette in green. `#000000`
base, `#07ad6d` foreground, `#018854` accent; red is kept for errors only.
`packages/scripts/theme.sh` selects it on a fresh install.

## Contents
`colors.toml`, `icons.theme`, `preview.png`,
[backgrounds/](backgrounds/README.md) (13 stills).

## Live config
`stow themes` installs the source at `~/.config/themes/themeLists/dhms/`;
`theme-set dhms` copies it into gitignored `current/theme/`. `colors.toml` is the
only color source: every app config is rendered from
[../../themed/](../../themed/README.md). The snapshot feeds btop, terminals,
Hyprland, shell, nvim, starship, and browser as listed in the
[themes root](../../README.md).

## Integration
`theme-template` picks the first wallpaper into `current/background` and pushes
the palette to the shell; re-run `theme-set dhms` after source edits.

## Generated state
`current/`, `theme`, `theme.name`, and picker previews are generated/gitignored.
Edit sources here or `.tpl` files in `../../themed/`; never edit `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
