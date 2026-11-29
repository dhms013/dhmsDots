# Nord backgrounds

Seven still wallpapers for the [Nord theme](../README.md).

## Contents
`1-city-view.png`, `2-night-hawks.png`, `3-place-to-unwind.jpg`,
`4-dragon.jpg`, `5-snow-dam.jpg`, `6-white-forest.jpg`,
`voxel-houses-monochrome.png`.

## Live config
`stow themes` maps this dir to `~/.config/themes/themeLists/nord/backgrounds/`;
`theme-set nord` copies it into gitignored `current/theme/backgrounds/`.
`theme-template` links the first sorted still (`1-city-view.png`) to
`current/background` (shell + lock screen); the picker lists this dir plus
`~/Pictures/backgrounds`. Rotation is picker/theme driven, not timed.

## Integration
`current/background` feeds the shell; previews fall back to the first wallpaper.

## Generated state
This dir is source; `current/` copies, `current/background`, and cached previews
are generated and gitignored. Edit here, not in `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
