# hyprland-preview-share-picker

Config for the screen-sharing picker used by xdg-desktop-portal-hyprland.

## Contents

- `config.yaml` — themed stylesheet, default `outputs` page, 1000x500 window, image sizing, CSS classes, `slurp -f '%o@%x,%y,%w,%h'` region command, hidden restore checkbox.

## Live config

Stow maps `hyprland-preview-share-picker/.config/hyprland-preview-share-picker/config.yaml`
→ `~/.config/hyprland-preview-share-picker/config.yaml`.

## Integration

[`xdph.conf`](../../../hypr/.config/hypr/xdph.conf) sets
`custom_picker_binary = hyprland-preview-share-picker`. `stylesheets` points at
`~/.config/themes/current/theme/hyprland-preview-share-picker.css`; region
selection shells out to `slurp`.

## Generated state

That CSS comes from
[`themed/hyprland-preview-share-picker.css.tpl`](../../../themes/.config/themes/themed/hyprland-preview-share-picker.css.tpl)
or a theme's own file via `theme-template`; `theme-set` swaps `current/theme`.
No generated files live here.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
