# dhms backgrounds

Thirteen still wallpapers for the default [dhms theme](../README.md).

## Contents
`01-green-street.png`, `func repeat.png`, `green-city.png`, `green-house.png`,
`home.png`, `ladder.jpg`, `office.jpg`, `railway.jpg`, `terminal.png`,
`torii.jpg`, `torii2.jpg`, `torii3.jpg`, `torii4.png`.

## Live config
`stow themes` maps this dir to `~/.config/themes/themeLists/dhms/backgrounds/`;
`theme-set dhms` copies it into gitignored `current/theme/backgrounds/`. Sort
order makes `01-green-street.png` first: `theme-template` and the installer
link it to `current/background` (shell + lock screen). The picker lists this
dir plus `~/Pictures/backgrounds`; no timer.

## Integration
`current/background` feeds the shell; previews use the parent `preview.png`.

## Generated state
This dir is source; `current/` copies, `current/background`, and cached previews
are generated and gitignored. Edit here, not in `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
