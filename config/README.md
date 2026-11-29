# Supplementary config

`config/` is the non-stowed counterpart to the stow packages. [`dotfiles.sh`](../packages/scripts/dotfiles.sh) copies its top-level entries with `cp -R config/* ~/.config/`, so these become plain files and directories, not symlinks.

## Contents

| Path | Role |
|------|------|
| [`environment.d/`](environment.d/README.md) | systemd user environment: GTK/Qt/XIM input-method variables |
| [`fcitx5/`](fcitx5/README.md) | fcitx5 global config, input-method groups, addon settings |
| [`imv/`](imv/README.md) | image viewer keys |
| [`mpv/`](mpv/README.md) | video player keys and directory playlist autoload |
| `user-dirs.dirs` | XDG folder locations; most point at `$HOME`, Downloads/Documents/Pictures/Videos/Work are real subdirs |
| [`uwsm/`](uwsm/README.md) | environment for apps launched through `uwsm-app --` |
| [`wireplumber/`](wireplumber/README.md) | ALSA soft-mixer rule fragment |
| [`xdg-desktop-portal/`](xdg-desktop-portal/README.md) | portal backend preference |
| [`yazi/`](yazi/README.md) | file manager settings, keys, and vendored trash plugin |

## Live config

```
config/environment.d/       -> ~/.config/environment.d/
config/fcitx5/              -> ~/.config/fcitx5/
config/imv/                 -> ~/.config/imv/
config/mpv/                 -> ~/.config/mpv/
config/user-dirs.dirs       -> ~/.config/user-dirs.dirs
config/uwsm/                -> ~/.config/uwsm/
config/wireplumber/         -> ~/.config/wireplumber/
config/xdg-desktop-portal/  -> ~/.config/xdg-desktop-portal/
config/xdg-terminals.list   -> ~/.config/xdg-terminals.list
config/yazi/                -> ~/.config/yazi/
```

Unlike the stow targets, these destinations are **not backed up** by `dotfiles.sh`: `cp -R` overwrites files in place and leaves extra live files untouched. The unquoted `config/*` glob also skips hidden top-level entries (there are none today), and every README.md here is copied too, including the third-party one under `yazi/plugins/`.

## Integration

- `dotfiles.sh` stows the other packages first, then runs this copy, then sends reload signals to kitty and ghostty; see [`AGENTS.md`](../AGENTS.md).
- [`defaults.sh`](../packages/scripts/defaults.sh) makes imv and mpv the MIME defaults; [`keybindings.lua`](../hypr/.config/hypr/keybindings.lua) opens yazi in a terminal.
- [`autostart.lua`](../hypr/.config/hypr/autostart.lua) starts fcitx5; the shell's keyboard-layout widget also accounts for fcitx5's virtual keyboard.
- [`services.sh`](../packages/scripts/services.sh) enables wireplumber; input-method provisioning also lives in migration [`1791654517.sh`](../packages/migrations/1791654517.sh).

## Generated state

This tree is mostly shipped snapshots, not live-owned state. fcitx5 and yazi rewrite parts of their own `~/.config` trees at runtime, so reinstalling overwrites local edits. `dotfiles.sh` also creates `~/.config/themes/current/` separately; that theme output is gitignored and must not be hand-edited.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
