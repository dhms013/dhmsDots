# btop

btop resource-monitor config: static settings in one file, colors via symlink.

## Contents

| Path | Purpose |
|------|---------|
| `btop.conf` | Braille graphs, 1 s refresh, cpu/mem/net/proc boxes, memory sorting, `vim_keys`, temp/battery/GPU options |
| `themes/` | Only `current.theme`; see [themes/README.md](themes/README.md) |

## Live config

```
btop/.config/btop/btop.conf            -> ~/.config/btop/btop.conf
btop/.config/btop/themes/current.theme -> ~/.config/btop/themes/current.theme
```

## Integration

`btop.conf` hardcodes `color_theme = "/home/dhms/.config/btop/themes/current.theme"`.
[`theme.sh`](../../../packages/scripts/theme.sh) creates that symlink;
[`theme-set`](../../../bin/theme-set) sends `SIGUSR2` after a theme switch.

## Generated state

The symlink points to generated `~/.config/themes/current/theme/btop.theme`,
rendered by `theme-template` from `themeLists/<name>/btop.theme` and
[`themed/btop.theme.tpl`](../../../themes/.config/themes/themed/btop.theme.tpl).
Edit sources, not output. `save_config_on_exit = true` lets btop rewrite
`btop.conf` in place.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
