# Omaled backgrounds

Six numbered WebP wallpapers for the [Omaled theme](../README.md).

## Contents
`0.webp`, `1.webp`, `2.webp`, `3.webp`, `4.webp`, `5.webp`.

## Live config
`stow themes` maps this dir to `~/.config/themes/themeLists/omaled/backgrounds/`;
`theme-set omaled` copies it into gitignored `current/theme/backgrounds/`.
`theme-template` links the first sorted still (`0.webp`) to
`current/background` (shell + lock screen); the picker lists this dir plus
`~/Pictures/backgrounds`. Rotation follows picker or theme changes, not a timer.

## Integration
`current/background` feeds the shell; the parent ships lock-screen images too.

## Generated state
This dir is source; `current/` copies, `current/background`, and cached previews
are generated and gitignored. Edit here, not in `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
