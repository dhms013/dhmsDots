# fastfetch

Three system-info layouts and a wrapper choosing one by terminal image
protocol. JSONC comments hold an unused uptime block.

## Contents

| File | Purpose |
|------|---------|
| `config.jsonc` | Default layout; ASCII logo from `~/.dhmsDots/bin/dhms.txt`, git branch and `theme-current` modules |
| `config_ghostty.jsonc` | kitty-protocol `archOmega.png` logo (height 17), shell module |
| `config_kitty.jsonc` | `kitty-icat` `megumin.gif` logo (height 25), green hardware keys |
| `ffetch_wrapper.sh` | Picks layout from `$TERM` (`ghostty`/`kitty`) or `$KITTY_LISTEN_ON` |
| `logo/` | Static assets; see [logo/README.md](logo/README.md) |

## Live config

```
fastfetch/.config/fastfetch/config.jsonc       -> ~/.config/fastfetch/config.jsonc
fastfetch/.config/fastfetch/ffetch_wrapper.sh  -> ~/.config/fastfetch/ffetch_wrapper.sh
```

## Integration

The Bash `fetch` alias in [`aliases`](../../../bash/.config/bash/aliases) runs
`~/.config/fastfetch/ffetch_wrapper.sh`. Configs call
`git -C $HOME/.dhmsDots rev-parse --abbrev-ref HEAD` and `theme-current`, which
reads generated `~/.config/themes/current/theme.name`.

## Generated state

No generated files here; `theme-current` output is written by `theme-template`
on `theme-set`, and `dhms.txt` is a checked-in asset. Caveat:
`config_kitty.jsonc` uses `$HOME/dhmsDots` (missing dot) for git, so that module
points at a nonexistent path.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
