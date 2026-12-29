# Arch package sources, updates and rebuilds

For questions and changes around pacman, paru, extra repos (`omarchy`,
`blackarch`), `pkg-update` and `dhms-update`.

## Source rules

Every package has one source, and only that source may update it.

1. Installed from a repo: always update from that repo, even when the AUR or
   another repo has a newer version. This includes `blackarch`.
2. Built locally: at the first update, take the first match in
   core -> extra -> multilib -> AUR -> omarchy -> blackarch, then pin it.
3. An AUR helper such as `paru` is expected to update from the AUR.

`pkg-update` implements these rules; `build_plan` resolves the sources and
local-build pins live in `~/.local/state/dhms/package-sources`. `dhms-update`
runs the version in the checkout, local changes included. Read
the code or run the plan before stating what it does: the intent in a script's
comments is not proof that the branch ever runs.

## 1. Find a package's real source

- `LC_ALL=C pacman -Qi <pkg>`: `Packager` plus `Validated By` identify the
  source. A signature with an archlinux.org, omarchy.org or nullsecurity.net
  packager means Arch, Omarchy or BlackArch. `Validated By: None` means a
  local or AUR build. If a signed package has an unknown packager, compare
  it with the repos that ship it.
- `Installed From` can be absent, so do not depend on it.
- `pacman -Sl` lists every repo that ships a name, in `pacman.conf` order.
- Do not use `pacman -Qm` to find AUR builds that a repo also ships. It lists
  only names found in no sync repo, so that overlap is always empty.

## 2. Predict what an update will do

- `pacman -Su` uses the first repo in `pacman.conf` that has the package and
  ignores newer versions in later repos. Order protects core/extra packages;
  it does not keep an `omarchy` package on `omarchy` if `extra` ships it too.
- `paru -Sua` skips an AUR build whose name also exists in a repo. Update it
  with `paru -S aur/<pkg>`.
- `-git` versions listed by the AUR can lag behind the installed build.
- List pending updates and their sources with `pkg-update --plan` (`--tsv` for
  scripts); it needs no root and installs nothing. `dhms-update plan` shows the
  same list and then asks Update or Quit; the bar's update icon opens it. Cross-check it with
  `checkupdates` and `paru -Qua`. Plain `pacman -Qu` reads the last synced database and can
  report nothing while updates exist. Avoid a bare `pacman -Sy`, which sets
  up a partial upgrade.
- Dry-run a mixed-source upgrade with
  `pacman -Sup --print-format '%r/%n %v' <repo>/<pkg>`.

## 3. Change the updater

- Keep repo upgrades in one transaction and name a differing source as
  `<repo>/<pkg>`. Splitting it separates libraries from their rebuilt users.
- Pass every local or AUR build to the repo upgrade's `--ignore`. That also
  stops a repo package from replacing it.
- Read exit codes by tool: `checkupdates` returns 2 for "no updates", and
  `paru -Qua` returns 1 both for "none" and for errors, so check its stderr.
- In loops over all installed packages, set `REPLY` instead of using `$(...)`.
  A subshell per package adds seconds.
- Apply the source rules everywhere pending packages are listed: the main
  upgrade, the retry path, the summary and the bar's update icon. Otherwise a
  blocked update shows up as a failure or keeps the icon lit.
- If a source drops a package, keep the installed version and report it. If
  the AUR is unreachable, pin nothing and hold the affected packages.
- A Wi-Fi login page can be saved as `<repo>.db` or `<repo>.db.sig`. A bad
  signature fails every later sync; a bad database counts as up to date and
  hides updates. `pkg-update --plan` deletes such files from its private copy
  (`~/.cache/dhms/pkg-plan-db`). It does not clean `/var/lib/pacman/sync`: check
  there with `file /var/lib/pacman/sync/*` if a real sync reports `GPGME error`.
- One unreachable repo must not fail the whole list: `--plan` uses that repo's
  last copy, names it, and ends the `--tsv` output with `incomplete`.
- `checkupdates` hides pacman's errors. For the reason, run `fakeroot -- pacman
  -Sy --disable-sandbox-filesystem --dbpath <copy> --logfile /dev/null` on a
  copy of the private database.
- `dhms-update` must run unattended apart from its branch choice, the sudo
  password and the reboot question. Keep previews and confirmations in the
  `plan` subcommand, and the update computation in `pkg-update`.
- `dhms-update` rebases the machine branch onto `main` and restores local
  changes before it runs `pkg-update` and the other steps, so they use the
  branch's own commits and uncommitted edits. Only "Stay on main" leaves the
  branch's commits out. A change must still be on `main` to reach other machines.
- Copy the look of `post_update`/`show_update_log` for update lists: a
  `gum style` box, then `gum log` lines as `pkg: installed -> available` with
  the source.
- To check which version of a step runs, have stand-in steps log the branch and the
  file contents they see. Checking only the final state misses a wrong order.
- `dhms-floating-terminal` always ends with a keypress prompt. Use
  `dhms-terminal` for a window that must close at once.
- Test with stand-ins for `pacman`, `pacman-conf`, `checkupdates`, `paru`,
  `curl` and `sudo`, with `XDG_STATE_HOME`, `XDG_CACHE_HOME` and `TMPDIR` in
  scratch. Make the fake `pacman -Su` take the first repo that has a package
  and honour `--ignore`, then compare the final versions, not just the
  arguments. Cover each source rule, a second run with saved pins, a dropped
  package, the AUR down and a failed download.
- Then run `--plan` on the real system before any real upgrade. The real
  upgrade needs the user's password: leave it to them and say it is not done.

## 4. Rebuild a package against a newer library

First check the live repo for a newer `pkgrel`; an official rebuild is better.
Otherwise rebuild the same version:

```bash
paru -G <pkg> && cd <pkg>
sed -i 's/^pkgrel=.*/pkgrel=<current>.1/' PKGBUILD
makepkg -sir
```

The `.1` suffix sorts above the installed release and below the next official
one, so the official rebuild replaces it. Give the check that proves the fix
and the rollback (`sudo pacman -S extra/<pkg>`), and say which commands have
not been run.

## 5. Set up an extra repo in the installer

The order matters:

1. Copy the `pacman.conf` that lists the repo.
2. Sync before the first install. While any listed repo has no database, pacman
   refuses every install with `could not find database`, Arch packages included. Use
   `-Syu` on a new machine to avoid a partial upgrade; on one that is already set up
   use `-Sy` and leave upgrades to `pkg-update`, which keeps the source rules.
3. Trust the signing key through `bin/keyrings`, after installing what it uses
   (`gum`). The public key ships as `packages/pacman/omarchy.asc`, so a new machine
   needs no keyserver.
4. Install the repo's own keyring package for later keys, then its packages. If the
   key step fails, still install the Arch packages, but report the run as failed.

A keyring can hold several keys. Check which one signs the packages:
`curl -fsSL <package url>.sig | gpg --list-packets`.

Prove it with the real pacman, without root: `bwrap --unshare-user --uid 0 --gid 0
--unshare-pid --die-with-parent` with network access and scratch `--dbpath`,
`--cachedir` and `--gpgdir`. Remove `DownloadUser` from the config copy and add
`--disable-sandbox --logfile /dev/null`. Download one small package with `-Swdd`,
once without the key (must be rejected) and once with it. Without
`--die-with-parent`, the `gpg-agent` it starts keeps the sandbox alive.
