# Ghostty

Terminal config for appearance and split navigation; colors are themed.

## Contents

- `config` — includes `~/.config/themes/current/theme/ghostty.conf`; opacity 0.8, font size 8, bar cursor, `ctrl+shift+h/j/k/l` splits and `ctrl+h/j/k/l` goto-split.

## Live config

Stow maps `ghostty/.config/ghostty/config` → `~/.config/ghostty/config`;
[`dotfiles.sh`](../../../packages/scripts/dotfiles.sh) sends `SIGUSR2` to
running instances after stowing.

## Integration

[`dhms-display-text-size`](../../../bin/dhms-display-text-size) sed-edits
`font-size` and signals `SIGUSR2`. [`dhms-theme-live`](../../../bin/dhms-theme-live)
reads the generated include; [`windows.lua`](../../../hypr/.config/hypr/windows.lua)
tags Ghostty as a terminal. [`dhms-terminal-open`](../../../bin/dhms-terminal-open)
defaults to foot.

## Generated state

The include is rendered by `theme-template` from `themeLists/<name>/ghostty.conf`
and [`themed/ghostty.conf.tpl`](../../../themes/.config/themes/themed/ghostty.conf.tpl).
Edit sources, never generated output.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
