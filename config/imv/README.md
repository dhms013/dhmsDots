# imv

The image viewer's key map. imv is the MIME default for common image types, and Hyprland floats its window.

## Contents

- `config` — four binds under `[binds]`: `h` and `k` go to the previous image, `l` and `j` go to the next. Both row and column keys move through the same list; there are no zoom, fullscreen, or quit overrides here.

## Live config

`config/imv/config` → `~/.config/imv/config`, copied by [`dotfiles.sh`](../../packages/scripts/dotfiles.sh). There is no symlink and no backup of the destination.

## Integration

[`defaults.sh`](../../packages/scripts/defaults.sh) sets `imv.desktop` as the handler for PNG, JPEG, GIF, WebP, BMP, and TIFF. [`windows.lua`](../../hypr/.config/hypr/windows.lua) matches class `^(imv)$` and makes the window floating and centered. imv is listed in [`pkgList`](../../packages/pkgList).

## Generated state

None. imv writes no state into this directory; runtime changes such as zoom or fullscreen are not persisted, and a reinstall overwrites local edits to `config`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
