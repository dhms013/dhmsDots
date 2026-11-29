# systemd user environment

`envvars.conf` tells GTK and Qt applications to use fcitx, and sets the XIM modifier for applications that still read `XMODIFIERS`.

## Contents

| File | Role |
|------|------|
| `envvars.conf` | `GTK_IM_MODULE=fcitx`, `QT_IM_MODULE=fcitx`, `XMODIFIERS=@im=fcitx` (the last line has trailing spaces; harmless) |

## Live config

`config/environment.d/envvars.conf` → `~/.config/environment.d/envvars.conf`, copied by [`dotfiles.sh`](../../packages/scripts/dotfiles.sh). Migration [`1791654517.sh`](../../packages/migrations/1791654517.sh) also backs up that directory and installs this single file.

The name matters: systemd's user environment generator reads `*.conf` files in `~/.config/environment.d/`. This is not sourced by Bash, so a plain shell script does not inherit these values from the file itself.

## Integration

[`autostart.lua`](../../hypr/.config/hypr/autostart.lua) starts `uwsm-app -- fcitx5 -d` on `hyprland.start`; these variables are what route GTK/Qt key events into it. See [`fcitx5/`](../fcitx5/README.md) for the input-method side.

## Generated state

None shipped. Variables reach new processes from the systemd user manager at login; a running app may need a fresh login or `systemctl --user import-environment` to see a change. `dotfiles.sh` overwrites the file without a backup.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
