# uwsm environment

UWSM (Ultimate Wayland Session Manager) reads these files for applications started with `uwsm-app --`. They put the dhms helpers on `PATH` and set the default terminal and editor.

## Contents

| File | Role |
|------|------|
| `env` | Exports `PATH=$HOME/.dhmsDots/bin:$PATH` and `DHMSDOTS_PATH="$HOME/.dhmsDots"`, then sources `~/.config/uwsm/default` |
| `default` | Exports `TERMINAL=xdg-terminal-exec` and `EDITOR=nvim`; kept separate so it can be sourced on its own |

## Live config

```
config/uwsm/env      -> ~/.config/uwsm/env
config/uwsm/default  -> ~/.config/uwsm/default
```

Both are copied by [`dotfiles.sh`](../../packages/scripts/dotfiles.sh), without a backup step. `env` sources the *live* `~/.config/uwsm/default` by absolute path, not the repo copy.

## Integration

- [`autostart.lua`](../../hypr/.config/hypr/autostart.lua) wraps hypridle, quickshell, and fcitx5 in `uwsm-app --`; [`keybindings.lua`](../../hypr/.config/hypr/keybindings.lua) does the same for foot, the browsers, and WhatsApp.
- [`dhms-terminal-open`](../../bin/dhms-terminal-open), [`dhms-terminal`](../../bin/dhms-terminal), and [`restart-quickshell`](../../bin/restart-quickshell) all use `uwsm-app --`, so they inherit this environment.
- `TERMINAL=xdg-terminal-exec` resolves through [`xdg-terminals.list`](../README.md), which names foot.

## Generated state

None. Caveat: the repo location is hardcoded twice (`$HOME/.dhmsDots`), so moving the checkout breaks `PATH` and `DHMSDOTS_PATH` for uwsm-managed apps until `env` is updated. Add plain `export` lines only: UWSM sources these files as shell code.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
