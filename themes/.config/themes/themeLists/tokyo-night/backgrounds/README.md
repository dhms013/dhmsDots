# Tokyo Night backgrounds

Six neon still wallpapers for the [Tokyo Night theme](../README.md).

## Contents
`1-neon box.jpg`, `2-neon house.png`, `3-neon city.jpg`, `4-neon alley.jpg`,
`5-neon opor ayam.png`, `6-neon garage.jpg`.

## Live config
`stow themes` maps this dir to
`~/.config/themes/themeLists/tokyo-night/backgrounds/`; `theme-set tokyo-night`
copies it into gitignored `current/theme/backgrounds/`. `theme-template` links
the first sorted still to `current/background` (shell + lock screen); the
picker lists this dir plus `~/Pictures/backgrounds`. No timer.

## Integration
`current/background` feeds the shell; previews use the parent `preview.png`.

## Generated state
This dir is source; `current/` copies, `current/background`, and cached previews
are generated and gitignored. Edit here, not in `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
