# Desktop portals

A single preference file chooses which backends answer xdg-desktop-portal requests such as file pickers and screen sharing.

## Contents

- `hyprland-portals.conf` — `[preferred]` with `default=hyprland;gtk`: try the Hyprland portal first, then GTK as fallback.

## Live config

`config/xdg-desktop-portal/hyprland-portals.conf` → `~/.config/xdg-desktop-portal/hyprland-portals.conf`, copied by [`dotfiles.sh`](../../packages/scripts/dotfiles.sh) with no backup of the destination. Portal config files are read by basename, so the filename is fixed.

## Integration

Hyprland's own [`xdph.conf`](../../hypr/.config/hypr/xdph.conf) configures screencast behavior and the custom preview picker; it does not choose the backend. That choice is here. [`pkgList`](../../packages/pkgList) includes `xdg-desktop-portal-gtk` but not the `hyprland` backend, so the first preference depends on that package being installed separately; otherwise GTK handles the request.

## Generated state

None. Portals create runtime state in `~/.local/share/xdg-desktop-portal/` and under `XDG_RUNTIME_DIR`, not in this file, and `dotfiles.sh` overwrites local edits on reinstall.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
