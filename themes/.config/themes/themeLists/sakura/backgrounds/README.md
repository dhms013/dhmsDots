# Sakura backgrounds

Six still wallpapers for the [Sakura theme](../README.md).

## Contents
`1-sakura moon.jpg`, `2-sakura moon art.jpg`, `3-sakura no hana.jpg`,
`4-WWM 1.jpg`, `5-WWM 2.jpg`, `7-WWM 3.jpg`.

## Live config
`stow themes` maps this dir to `~/.config/themes/themeLists/sakura/backgrounds/`;
`theme-set sakura` copies it into gitignored `current/theme/backgrounds/`.
`theme-template` links the first sorted still to `current/background` (shell +
lock screen); the picker lists this dir plus `~/Pictures/backgrounds`. Rotation
follows picker or theme changes, not a timer.

## Integration
`current/background` feeds the shell; previews use the parent `preview.png`.

## Generated state
This dir is source; `current/` copies, `current/background`, and cached previews
are generated and gitignored. Edit here, not in `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
