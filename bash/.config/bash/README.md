# Bash config

Interactive Bash setup: `rc` sources five focused files, and `functions`
loads the Bash modules in `modules/`. This is Bash-only; zsh and fish are not
supported.

## Contents

| File | Purpose |
|------|---------|
| `rc` | Source order: `aliases`, `envs`, `functions`, `init`, `shell`; binds `inputrc` only for interactive shells |
| `aliases` | `eza`, `fzf`, git short aliases, `fetch`, `t`, `n`, and `c` |
| `envs` | `SUDO_EDITOR` from `$EDITOR`, FZF/bat/man defaults, newest OpenJDK `JAVA_HOME`, `PATH`, `DHMSDOTS_PATH`, optional `direnv` hook |
| `functions` | Sources module files in `~/.config/bash/modules/`, skipping Markdown |
| `init` | Optional `starship`, `zoxide`, and system `fzf` completion/keybindings |
| `inputrc` | Readline: arrow-key history search, case-insensitive completion, hidden-file rules |
| `shell` | History append/size, `bash_completion`, `set +h` for mise, `thefuck --alias` |
| `modules/` | Optional command groups; see [modules/README.md](modules/README.md) |

## Live config

`packages/scripts/dotfiles.sh` stows the `bash` package:

```
bash/.config/bash/envs       -> ~/.config/bash/envs
bash/.config/bash/inputrc    -> ~/.config/bash/inputrc
bash/.bashrc                 -> ~/.bashrc
```

An existing `~/.bashrc` is moved to `~/.bashrc.bak.<timestamp>` first. A real
`~/.config/bash` is not moved, so a file there with the same name makes stow stop.

## Integration

`~/.bashrc` sources `~/.config/bash/rc` and then runs `show-logo`. `envs` puts
`$HOME/.dhmsDots/bin` on `PATH`, making `dhms`, `theme-set`, and the other
[`bin/` helpers](../../../bin/) available, and exports `DHMSDOTS_PATH` for
scripts that need the repo root. `JAVA_HOME` is recomputed at every shell start
from `/usr/lib/jvm/java-*-openjdk` using `sort -V`, so JDK upgrades do not leave
a stale path; without a JDK it stays unset.

Aliases reach other stowed packages: `fetch` runs the
[fastfetch wrapper](../../../fastfetch/.config/fastfetch/README.md), `icat` /
`megumin` use [kitty](../../../kitty/.config/kitty/README.md), and `t` attaches
or creates a [tmux](../../../tmux/.config/tmux/README.md) session named `dhms`.
All source paths are hardcoded `~/.config/bash/...`, so moving this directory
requires editing `rc` and `functions`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
