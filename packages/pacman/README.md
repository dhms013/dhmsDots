# pacman configuration

Source config for the system package manager, copied once per installer run by `install.sh`.

## Contents

`pacman.conf` sets `Color`, `ILoveCandy`, `VerbosePkgLists`, `ParallelDownloads = 10`, `DownloadUser = alpm`, `HoldPkg = pacman glibc`, and global `SigLevel = Required DatabaseOptional`. Repos are core, extra, multilib (via mirrorlist include), then `omarchy` deliberately last with no per-repo `SigLevel`.

## Live config

`../scripts/install.sh` backs up `/etc/pacman.conf` to `/etc/pacman.conf.bak.<timestamp>` (nearest second) and copies this file over it before installing anything. Later migrations edit that system file in place: `1789841225.sh` inserts `[omarchy]` before `[blackarch]`, `1789841818.sh` strips the per-repo `SigLevel` that broke `pacman -Sy`.

## Integration

`../pkgList` is installed only after this config is in place. `../../bin/keyrings` signs the omarchy key `40DFB630FF42BCFFB047046CF0134EE680CAC571` before the repo can be used. `../../bin/pkgadd`, `pkgdrop`, `pkg-missing` and `pkg-present` are the helpers migrations use.

## Generated state

The live file and its timestamped backup are in `/etc`; this repo copy is authoritative — edit it here, not in `/etc`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
