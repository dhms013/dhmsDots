# Bash modules

[`../functions`](../functions) sources the module files at interactive shell
startup and skips Markdown files and subdirectories.

## Contents

| File | Commands |
|------|----------|
| `compression` | `compress`, `decompress`, `video-compress` (two-pass ffmpeg to a target size in MB) |
| `drives` | `iso2sd`, `format-drive` (sudo `dd`/`parted`/`mkfs.exfat`) |
| `git` | `gp`, `gpr`, `gcp`, `gcpp`, `gcpr` (create a PR with `gh`, then optionally merge it) |
| `herdr` | `codex` wrapper, `hdl`, `hds`, `hdlm`, `hsl` |
| `hermes` | `hermes` wrapper so Shift+Enter works in the TUI inside Herdr |
| `ssh-port-forwarding` | `fip`, `dip`, `lip` |
| `tmux` | `tdl` (requires `$TMUX`/`$TMUX_PANE`) |
| `transcoding` | ffmpeg and ImageMagick helpers |

## Live config

`bash/.config/bash/modules/tmux` → `~/.config/bash/modules/tmux` via stow;
open a new shell to load a newly installed module.

## Integration

Herdr helpers need `HERDR_*` variables (`codex` adds `--no-daemon` when
`HERDR_ENV=1`); `tdl` mirrors the Herdr layout using `$TMUX_PANE`. `drives` uses
sudo and `lsblk`/`parted`, and `iso2sd` picks the drive with `gum`; `git` helpers use `gum` and aliases in `../aliases`.
These are plain Bash sources; session state lives outside the directory.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
