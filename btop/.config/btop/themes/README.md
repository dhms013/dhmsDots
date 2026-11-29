# btop themes

Only the btop theme selector lives here; colors come from the theme engine.

## Contents

- `current.theme` — symlink to `/home/dhms/.config/themes/current/theme/btop.theme`.

## Live config

Stow maps `btop/.config/btop/themes/current.theme` →
`~/.config/btop/themes/current.theme`, as read by the [parent `btop.conf`](../README.md).

## Integration

[`theme.sh`](../../../../packages/scripts/theme.sh) recreates the symlink with
`rm -rf` + `ln -snf`; [`theme-set`](../../../../bin/theme-set) signals btop to
reread it.

## Generated state

The target is rendered by `theme-template` from `themeLists/<name>/btop.theme`
and [`themed/btop.theme.tpl`](../../../../themes/.config/themes/themed/btop.theme.tpl).
The absolute `/home/dhms` path breaks elsewhere; edit sources, not output.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
