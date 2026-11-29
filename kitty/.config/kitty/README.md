# Kitty

Small kitty config delegating colors to the active theme.

## Contents

- `kitty.conf` — includes `~/.config/themes/current/theme/kitty.conf`; auto fonts, `font_size 8.0`, opacity 0.8.

## Live config

Stow maps `kitty/.config/kitty/kitty.conf` → `~/.config/kitty/kitty.conf`;
[`dotfiles.sh`](../../../packages/scripts/dotfiles.sh) sends `SIGUSR1` to
running instances after stowing.

## Integration

Bash `icat`/`megumin` in [`aliases`](../../../bash/.config/bash/aliases) use
`kitty +kitten icat`; the fastfetch wrapper detects `$TERM` or
`$KITTY_LISTEN_ON`. [`dhms-display-text-size`](../../../bin/dhms-display-text-size)
sed-edits `font_size`, signals `USR1`, and reads this file.
[`windows.lua`](../../../hypr/.config/hypr/windows.lua) tags kitty as a terminal.

## Generated state

The include is rendered by `theme-template` from `themeLists/<name>/kitty.conf`
and [`themed/kitty.conf.tpl`](../../../themes/.config/themes/themed/kitty.conf.tpl).
Edit sources, never generated output.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
