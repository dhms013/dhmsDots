# packages/scripts

The twelve installer modules executed by `../../install.sh` (Arch only, sudo required). Each is a standalone Bash script with a `dhms:summary=` header; several are marked `dhms:requires-sudo=true`. They are also ordinary `dhms` commands via `../../bin/dhms`.

## Contents

| Module | Live effect |
|--------|-------------|
| `logo.sh` | Prints the ANSI logo; no machine changes |
| `resolver.sh` | Enables/starts `systemd-resolved`, then symlinks its stub over `/etc/resolv.conf` |
| `install.sh` | Backs up and replaces `/etc/pacman.conf`, installs `base-devel git`, builds `paru` from AUR, installs `../pkgList` (repo via pacman, rest via paru, per-package retry) |
| `dotfiles.sh` | Timestamped backup of every stow target, then stows `bash btop fastfetch foot ghostty hypr hyprland-preview-share-picker kitty nvim shell themes tmux`, plus `herdr` with `--no-folding` (copies `~/.config/herdr` to a timestamped `.bak`, then links each tracked file); copies `config/*` into `~/.config`, chmod 775 `bin/`, creates `~/.config/themes/current`, runs `bin/setup-herdr`, signals kitty/ghostty to reload |
| `services.sh` | `systemctl --user enable --now pipewire pipewire-pulse wireplumber`, `sudo systemctl enable power-profiles-daemon`, `sudo updatedb`, lock screen PAM through `bin/dhms-apply-lock-pam` |
| `dirs.sh` | `mkdir -p` for `~/Downloads`, `~/Documents`, `~/Work`, `~/Pictures/Screenshots`, `~/Videos/Screenrecords` |
| `defaults.sh` | Refreshes the desktop database; xdg defaults: images→imv, browser/mail→helium.desktop, video→mpv, text→nvim |
| `browsers.sh` | See [../browser/README.md](../browser/README.md): policy dirs, per-browser flags, native hosts, `theme-browser` |
| `theme.sh` | GTK/icon settings, initial `dhms` theme + wallpaper links, btop/nvim/starship theme consumers; sudo icon cache refresh |
| `sddm.sh` | See [../sddm/README.md](../sddm/README.md): copies theme to `/usr/share/sddm/themes`, writes `/etc/sddm.conf` |
| `migrations.sh` | Runs `migrate-run`, for changes the other modules do not make |
| `uninstall.sh` | `sudo pacman -Rns` of `htop vim dolphin dunst` when installed |

## Live config

Run order is `logo → resolver → install → dotfiles → services → dirs → defaults → browsers → theme → sddm → migrations → uninstall`, with `sudo usermod -aG input "$USER"` injected after `resolver.sh` and a reboot at the end. A failed module does not stop the others, but `install.sh` then lists it, exits 1 and does not reboot. `browsers.sh` uses `set -euo pipefail` and resolves the real user under sudo via `SUDO_USER`; package failures in `install.sh` warn and continue, then make the module fail.

## Integration

`bin/` helpers called from here: [theme-browser](../../bin/theme-browser), `dhms-shell`, [migrate-run](../../bin/migrate-run), and the `pkgadd`/`pkgdrop` helpers migrations use. New machine-only changes belong in `migrations/`, not in these modules: a reinstall repeats every module, while a migration runs once per machine.

## Generated state

Timestamped `.bak.$(date +%Y%m%d-%H%M%S)` copies of `/etc/pacman.conf` and `/etc/sddm.conf`, timestamped backups of stow targets, the `/etc/resolv.conf` symlink, enabled services, XDG mime state, `~/.cache/dhms/nvim-live/neovim.lua`, and `~/.local/state/dhms/migrations/` markers.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
