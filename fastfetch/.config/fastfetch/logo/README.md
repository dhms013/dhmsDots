# fastfetch logos

Static image assets for the layouts in the [parent directory](../README.md).

## Contents

| File | Used by |
|------|---------|
| `archOmega.png` | `config_ghostty.jsonc` (`logo.type: kitty`, height 17) |
| `megumin.gif` | `config_kitty.jsonc` (`kitty-icat`, height 25) and the Bash `megumin` alias |

## Live config

Stow maps them to `~/.config/fastfetch/logo/archOmega.png` and
`~/.config/fastfetch/logo/megumin.gif`; configs use those `~` paths.

## Integration

Both render via the kitty graphics protocol; a plain TTY falls back to the
ASCII logo in [`bin/dhms.txt`](../../../../bin/dhms.txt).
[`ffetch_wrapper.sh`](../ffetch_wrapper.sh) picks the layout and logo. These are
checked-in assets, not generated output.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
