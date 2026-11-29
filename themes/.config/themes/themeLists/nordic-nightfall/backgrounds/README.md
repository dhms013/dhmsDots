# Nordic Nightfall backgrounds

Six WebP stills and six matching MP4 animations for the
[Nordic Nightfall theme](../README.md).

## Contents
`001` through `006` each have a `.webp` and `.mp4`: winter shadowed snow,
winter aurora-lit snow, forest cabin, forest cabin clearing, frozen lake aurora,
and frozen lake valley. See the [theme README](../README.md) for full names.

## Live config
`stow themes` maps this dir to `~/.config/themes/themeLists/nordic-nightfall/backgrounds/`;
`theme-set nordic-nightfall` copies it into gitignored `current/theme/backgrounds/`.
`theme-template` and the picker accept stills only, so the first `.webp` becomes
`current/background` (shell + lock screen); MP4s are shipped but not picked.
Rotation follows picker or theme changes, not a timer.

## Integration
`current/background` feeds the shell; previews use the parent `preview.png`.

## Generated state
This dir is source; `current/` copies, `current/background`, and cached previews
are generated and gitignored. Edit here, not in `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
