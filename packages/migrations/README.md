# migrations

One-shot scripts that adapt an existing machine to changes the plain installer cannot express safely. `../../bin/migrate-run` executes each pending script in filename (Unix timestamp) order, once per machine.

## Contents

Seven shipped scripts, each named `<unix-timestamp>.sh`:

| Migration | Effect |
|-----------|--------|
| `1796196398.sh` | Switches installed `opencode-bin` to `opencode-beta`; with `opencode-beta` installed, also removes the `opencode-agent-skills` plugin from the OpenCode config and installs the Herdr integration |
| `1797219363.sh` | Installs the `dhms lint` linters: shellcheck, lua (`luac`), qt6-declarative (Qt 6 `qmllint`), jq |
| `1797909910.sh` | Installs pacman-contrib if missing, sets `PACCACHE_ARGS=-k2` and enables `paccache.timer` (weekly pacman cache cleanup) |
| `1798429190.sh` | If `~/.config/herdr` is not fully linked, copies it to a timestamped `.bak` and re-stows `herdr` file by file (`--no-folding`), moving aside real files in the way; then runs `bin/setup-herdr` to register and check the agent-toasts plugin and agent integrations |
| `1798530412.sh` | Installs `yt-dlp`, which the browser download extension runs |
| `1798734750.sh` | Installs `libva-utils` (vainfo) if missing, so the video decoding check can verify VA-API |
| `1798734751.sh` | On `B650M Pro RS`, adds `nct6775` to `/etc/modules-load.d/dhms-fan.conf` and loads it now, so the desktop fan PWM survives reboots; other boards skip |

## Live config

`migrate-run` keeps a marker per completed name in `~/.local/state/dhms/migrations/` and never prompts, because `dhms-update` runs it unattended. A failed migration does not stop the later ones; it gets no marker, so the next run retries it, and `migrate-run` exits 1 at the end. To give up on one, create an empty file with its name in `.../migrations/skipped/`; either file skips future runs. Migrations must not prompt either. Scripts run as the user with `bin/` on `PATH`, so `pkgadd`, `pkgdrop`, `pkg-missing`, `pkg-present`, `sudo`, and `gum` are available. `../../bin/migrate-add` creates a new empty script named from the latest commit's Unix timestamp, or the next free second. End every `pkgadd` with `|| exit 1`: a migration's status is that of its last command, and a zero marks it as done.

## Integration

`dhms-update` runs `migrate-run` after pulling updates. A fresh install runs it through `../scripts/migrations.sh`, so each one must also work on a machine that has just been set up. They reuse `bin/` helpers and stow packages the same way as `../scripts/dotfiles.sh`.

## Generated state

State markers under `~/.local/state/dhms/migrations/`, plus system backups. DO NOT EDIT an already-shipped migration: machines that ran it will never execute it again, so edits only affect fresh installs and machines where it is still pending. Backups use timestamped `.bak.$(date +%Y%m%d-%H%M%S)`.

Delete a migration once every machine has run it and the installer covers what it did. Move anything a fresh install still needs into `../scripts/` first. The markers it leaves behind are harmless.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
