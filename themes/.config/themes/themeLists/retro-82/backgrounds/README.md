# Retro 82 backgrounds

Five still wallpapers for the [Retro 82 theme](../README.md).

## Contents
`01-retro-spective.jpg`, `02-chess-gate.jpeg`, `03-in-the-groove.jpg`,
`04-walkman_LE_upscale_gentle.jpg`, `05-cassette.jpg`.

## Live config
`stow themes` maps this dir to `~/.config/themes/themeLists/retro-82/backgrounds/`;
`theme-set retro-82` copies it into gitignored `current/theme/backgrounds/`.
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
