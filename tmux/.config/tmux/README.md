# tmux

Terminal multiplexer config with vi copy mode, Ctrl-Space prefix, 1-based
indexes, and TPM plugins.

## Contents

| Section | Behavior |
|---------|----------|
| Prefix | `C-Space` primary, `C-b` secondary, `q` reloads this file |
| Copy | Vi mode, `v` begin selection, `y` copy and cancel |
| Panes | `h`/`v` split in current path, `x` kill, `C-M-h/j/k/l` focus, `C-M-S-*` resize |
| Windows/sessions | `c`/`C` new, `r`/`R` rename, `X`/`K` kill, `M-1..9` select, `P`/`N` switch |
| General | `tmux-256color`, RGB, mouse, 50k history, focus events, clipboard, passthrough |
| Status | Top bar with hardcoded blue/gray colors |
| Plugins | `tpm`, `tmux-resurrect`, `tmux-continuum`; `continuum-restore on`; TPM `run` last |

## Live config

Stow maps `tmux/.config/tmux/tmux.conf` → `~/.config/tmux/tmux.conf`; `bind q`
sources that live path.

## Integration

The Bash `t` alias in [`aliases`](../../../bash/.config/bash/aliases) attaches
or creates `dhms`. [`modules/tmux`](../../../bash/.config/bash/modules/tmux)
adds `tdl`, which needs `$TMUX`/`$TMUX_PANE` and runs `$EDITOR` plus AI panes.
[Foot's `foot.ini`](../../../foot/.config/foot/foot.ini) sends Shift+Return as
CSI-u; the Hyprland tmux bind is commented out.

## Generated state

No generated files here; status colors are literal values, not theme-template
output. Restore data lives outside the repo, and TPM is hardcoded to
`~/.tmux/plugins/tpm/tpm`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
