# bin

`bin/` is the executable Bash command layer for desktop control, packages,
theme work, shell IPC, and setup. It is not a stow package:
[`bash/.config/bash/envs`](../bash/.config/bash/envs) appends `$HOME/.dhmsDots/bin`
to `PATH` and exports `DHMSDOTS_PATH`.

`bin/dhms` resolves `dhms <group> <command> [args...]` from header metadata or a
filename route, prints help for incomplete commands, then `exec`s the target.

## Contents

```text
bin/
  dhms                 dispatcher, help, discovery, JSON/Markdown output
  dhms-<group>-<name>  grouped commands; plain names are older filename routes
  dhms.txt             ASCII logo printed by `show-logo`
```

```bash
dhms                         # help and group list
dhms theme set solarized-osaka
dhms audio output volume +5
dhms <group> --help
dhms <group> <command> --help
dhms commands [--all|--json|--markdown|--check]
```

`--json` fields: `route`, `binary`, `group`, `name`, `summary`, `args`, `examples`,
`aliases`, `requires_sudo`, `hidden`, `filename_route`, `routes`. `--check` reports 137 commands.

### Groups

Groups come from script metadata, including hidden scripts. A script without a
`group` header gets one from its filename prefix.

| Groups | Representative commands |
| --- | --- |
| `agent`, `audio`, `background`, `battery`, `bluetooth`, `brightness`, `browser` | `agent`, `audio output volume`, `background set`, `battery status`, `bluetooth power`, `brightness display`, `browser zen-theme` |
| `clipboard`, `close`, `cmd`, `disk`, `display`, `fan` | hidden `clipboard paste text`, `close all`, hidden `cmd present`, `disk speedtest`, `display text size`, `fan` (sudo) |
| `floating`, `git`, `hermes`, `hw`, `hyprland`, `kb` | `floating terminal`, hidden `git url check`, hidden `hermes theme set`, hidden `hw display`, `hyprland monitor scaling`, `kb swap` |
| `lint`, `lock`, `make`, `menu`, `migrate`, `monitor`, `network` | `lint`, `lock`, hidden `make colors`, `menu keybinds`, `menu plugin`, `migrate run` (sudo), hidden `monitor state`, `network status` |
| `notification`, `osd`, `pkg`, `pkgadd`, `pkgdrop`, `plugin` | `notification send`, `osd`, `pkg install`, `pkg aur install`, `pkg update`, `pkgadd`, `pkgdrop`, `plugin add` |
| `powerprofiles`, `reminder`, `restart`, `screenrecord`, `screenshot`, `setup` | `powerprofiles set`, hidden `reminder`, `restart quickshell`, `screenrecord`, `screenshot`, `setup dns` |
| `shell`, `show`, `sudo`, `suspend`, `system`, `terminal` | `shell` IPC, hidden `show logo`, hidden `sudo keep`, `suspend`, `system update`, `terminal open` |
| `test`, `theme`, `toggle`, `vm`, `weather`, `wiki` | `test`, `theme set`, `theme switcher`, `toggle bar`, `vm` (sudo), `weather location`, `wiki generate` |

### Header metadata

```bash
# dhms:summary=Read or change Tailscale state
# dhms:group=network
# dhms:name=tailscale
# dhms:args=<status|on|off|toggle>
# dhms:requires-sudo=true
```

Fields: `summary` (required), `group`, `name`, `args`, `alias`/`aliases`
(`|`-separated), `requires-sudo`, `hidden`, `examples`. Route is
`dhms <group> <name>`; without metadata `dhms-theme-set` falls back to
`dhms theme set`, and an empty `name=` gives `dhms fan`. `hidden=true` hides a
script from normal listings; `--all` shows it. `requires-sudo=true` is metadata,
not permission to prefix with `sudo` — scripts elevate internally and
`secure_path` cannot see `bin/`.

Hidden engine scripts: `theme-template`, `dhms-theme-render`, `dhms-theme-live`,
`make-colors`, `browser-copy-url-host`, `dhms-plugin-catalog` — called by commands or plugins.

## Live config

Scripts here change the machine, not just the repo: updates and migrations
(`dhms-update`, `pkg-update`, `migrate-run`); paru/pacman package work; theme
templates and live color pushes; shell plugins and bar widgets over IPC;
Hyprland, brightness, fan, audio, Bluetooth, battery, power, idle, lock, and
nightlight; screenshots, recording, clipboard, browser; network, VM, setup,
terminals, notifications, OSD.

`requires-sudo=true` marks `fan`, `migrate run`, `network tailscale`/`wifi`,
`pkg` install/update/remove/orphan cleanup, `setup fan`/`fingerprint`/`timezone`,
`system` keyrings/lock pam/set/update/updt, and `vm`. They elevate internally
(sudo, `sudo-keep`, or `pkexec` in `dhms-vm`); do not prefix with `sudo`, and
keep VM compose files in root-owned `/var/lib/dhms/vm`.

`uwsm-app --` launches apps in `dhms-terminal`, `dhms-terminal-open`,
`dhms-floating-terminal`, `dhms-clipboard-open`, `restart-quickshell`, `restart-services`,
`dhms-toggle-nightlight`, `toggle-idle`, and the VM desktop entry.

## Integration

Scripts drive the [Hyprland config](../hypr/.config/hypr/),
[theme engine](../themes/.config/themes/), and
[dhms shell](../shell/.config/shell/README.md). See [AGENTS.md](../AGENTS.md)
for branches; migrations live in [packages/migrations](../packages/migrations/).

Bash only; keep `set -euo pipefail` where established and match each file's style.
Verify with `dhms test` (see [tests](../tests/README.md)); SC2155 stays disabled in `.shellcheckrc`.
Comment only when intent is not obvious — the `dhms:*` header is required metadata.
Backups use `.bak.$(date +%Y%m%d-%H%M%S)`, never `.bak`. Failure paths must be
non-destructive: `dhms-update` puts local changes back before its steps run (so they
use this checkout's scripts) and keeps them in the stash on a conflict, plugin removals keep backups,
plugin updates show diffs before fast-forwarding. Prefer official repos; AUR pickers
show `paru -Si` and the PKGBUILD via `paru -Gp` before installing.

## Generated state

Nothing generated belongs in `bin/`; scripts there are source.

| Path | Purpose |
| --- | --- |
| `~/.local/state/dhms/` | fan/bar toggles, power profile, package sources, agent usage, `settings/weather.json`, `clipboard-history.json` |
| `~/.local/state/dhms/migrations/` | per-machine done/skipped markers |
| `/tmp/dhms/` | `dhms-update` and `dhms test` logs, last 10 of each |
| `~/.cache/dhms/` | theme, image, keybinding, and update-plan caches |
| `~/.cache/paru/packages` | AUR package list |
| `~/.config/dhms/plugins/` | git-managed plugin checkouts |
| `/var/lib/dhms/vm/` | root-owned VM compose state |

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
