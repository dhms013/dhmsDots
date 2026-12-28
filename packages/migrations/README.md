# migrations

One-shot scripts that adapt an existing machine to changes the plain installer cannot express safely. `../../bin/migrate-run` executes each pending script in filename (Unix timestamp) order, once per machine.

## Contents

Seventeen shipped scripts, each named `<unix-timestamp>.sh`:

| Migration | Effect |
|-----------|--------|
| `1776621512.sh` | Wipes stale `$HOME/.local/state/dhms` entries except `migrations/` and itself |
| `1781884567.sh` | Adds `foot` if missing |
| `1782061442.sh` | Stows foot config; backs up a non-repo `~/.config/foot` to `foot.bak` |
| `1783589849.sh` | Unstows foot, restores `foot.bak`, keeps the package |
| `1784615845.sh` | Swaps `speedtest-cli` for `ookla-speedtest-bin` |
| `1788680385.sh` | Installs Brave-Origin + defaults, provisions browsers, retires orphaned quickshell stow link, stows `shell` |
| `1789835046.sh` | Removes hyprlock package/PAM/config/cache, applies in-shell lock PAM via `bin/dhms-apply-lock-pam` |
| `1789841225.sh` | Adds `[omarchy]` to `/etc/pacman.conf` before `[blackarch]`, with timestamped backup |
| `1789841818.sh` | Strips per-repo `SigLevel` from `[omarchy]` so `pacman -Sy` keeps working |
| `1791527144.sh` | Installs Helium + gopass/browserpass/pass-import, reruns `browsers.sh` |
| `1791654517.sh` | Installs fcitx5 stack, provisions `~/.config/environment.d` and `~/.config/fcitx5` |
| `1791742724.sh` | Adds foot, stows it, comments out old `xdg-terminals.list` entries and makes foot default |
| `1791745829.sh` | Re-stows foot for its `X-TerminalArg*` desktop file and refreshes the desktop database |
| `1796196398.sh` | Switches installed `opencode-bin` to `opencode-beta` |
| `1797219363.sh` | Installs the `dhms lint` linters: shellcheck, lua (`luac`), qt6-declarative (Qt 6 `qmllint`), jq |
| `1797909910.sh` | Installs pacman-contrib if missing, sets `PACCACHE_ARGS=-k2` and enables `paccache.timer` (weekly pacman cache cleanup) |
| `1798429190.sh` | If `~/.config/herdr` is not fully linked, copies it to a timestamped `.bak` and re-stows `herdr` file by file (`--no-folding`), moving aside real files in the way; then runs `bin/setup-herdr` to register and check the agent-toasts plugin and agent integrations |

## Live config

`migrate-run` keeps a marker per completed name in `~/.local/state/dhms/migrations/` and never prompts, because `dhms-update` runs it unattended. A failed migration does not stop the later ones; it gets no marker, so the next run retries it, and `migrate-run` exits 1 at the end. To give up on one, create an empty file with its name in `.../migrations/skipped/`; either file skips future runs. Migrations must not prompt either. Scripts run as the user with `bin/` on `PATH`, so `pkgadd`, `pkgdrop`, `pkg-missing`, `pkg-present`, `sudo`, and `gum` are available. `../../bin/migrate-add` creates a new empty script named from the latest commit's Unix timestamp.

## Integration

Migrations are not part of the `../../install.sh` module order; run `migrate-run` explicitly after pulling updates. They reuse `bin/` helpers (`1789835046.sh`, `1791527144.sh` rerun `browsers.sh`) and stow packages the same way as `../scripts/dotfiles.sh`.

## Generated state

State markers under `~/.local/state/dhms/migrations/`, plus system backups. DO NOT EDIT an already-shipped migration: machines that ran it will never execute it again, so edits only affect fresh installs. Older shipped migrations use fixed-name backups (`foot.bak`) and one used `a+rw` policy dirs; current scripts use timestamped `.bak.$(date +%Y%m%d-%H%M%S)` and `root:wheel` 0775.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
