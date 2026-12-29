# Solarized Osaka backgrounds

One still wallpaper for the [Solarized Osaka theme](../README.md).

## Contents
`blue-hour-village.png`.

## Live config
`stow themes` maps this dir to
`~/.config/themes/themeLists/solarized-osaka/backgrounds/`; applying the theme
copies it into gitignored `current/theme/backgrounds/`. `theme-template` links
the only still to `current/background` (shell + lock screen); the picker lists
this dir plus `~/Pictures/backgrounds`. With one image there is no rotation;
there is no timer in any case.

## Integration
`current/background` feeds the shell; the parent ships a lock-screen image too.

## Generated state
This dir is source; `current/` copies, `current/background`, and cached previews
are generated and gitignored. Edit here, not in `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
