# Foot

Wayland terminal with theme colors and CSI-u bindings for TUIs.

## Contents

- `foot.ini` — `JetBrainsMono Nerd Font:size=7`, alpha 0.8, 10k scrollback, copy/paste, Shift+Return and Alt+Shift+Return CSI-u.

## Live config

`foot/.config/foot/foot.ini` → `~/.config/foot/foot.ini` via stow. The package's
`foot.desktop` is stowed to `~/.local/share/applications/`; see [`dotfiles.sh`](../../../packages/scripts/dotfiles.sh).

## Integration

`include=~/.config/themes/current/theme/foot.ini` supplies colors.
[`dhms-terminal-open`](../../../bin/dhms-terminal-open) launches `uwsm-app --
foot`; [`windows.lua`](../../../hypr/.config/hypr/windows.lua) tags foot as a
terminal. [`dhms-display-text-size`](../../../bin/dhms-display-text-size)
sed-edits `:size=`; foot has no reload signal, so running instances get a
restart notification instead.

## Generated state

The include is rendered by `theme-template` from
[`themed/foot.ini.tpl`](../../../themes/.config/themes/themed/foot.ini.tpl) or a
theme's own `foot.ini`; `theme-set` swaps `current/theme`. Edit sources, not output.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
