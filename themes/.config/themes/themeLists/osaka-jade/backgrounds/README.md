# Osaka Jade backgrounds

Three still wallpapers for the [Osaka Jade theme](../README.md).

## Contents
`1-glowing-city.jpg`, `2-shaded-entrance.jpg`, `3-old-town.jpg`.

## Live config
`stow themes` maps this dir to
`~/.config/themes/themeLists/osaka-jade/backgrounds/`; `theme-set osaka-jade`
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
