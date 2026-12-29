# Nordic Nightfall submission assets

Presentation assets for the [Nordic Nightfall theme](../README.md): a desktop
screenshot, its 4K source, and a wallpaper collage. They are documentation,
not palette or wallpaper inputs.

## Contents
`nordic-nightfall.webp`, `nordic-nightfall-4k.png`, `wallpapers-collage.webp`.
The theme README references them by relative path.

## Live config
`stow themes` installs this dir at
`~/.config/themes/themeLists/nordic-nightfall/submission-assets/`. Applying the theme copies the whole source, including this dir, into
gitignored `current/theme/`. No application links or reads these assets: the
wallpaper set is [../backgrounds/](../backgrounds/README.md) and the picker
thumbnail is the parent `preview.png`.

## Integration
The shell gets its colors from `current/theme/colors.toml` and `shell.toml`,
not from these images; rendering uses `themed/*.tpl`.

## Generated state
This dir is source; the `current/theme/submission-assets/` copy is generated
and gitignored. Update assets here, never in `current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
