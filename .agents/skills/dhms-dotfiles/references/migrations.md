# Installer and migrations

For `install.sh`, `packages/scripts/`, `packages/migrations/`, and features that
work on one machine but not on another.

## 1. Find what git does not carry

List what the feature needs outside the repo: registrations, enabled services,
PAM files, default apps, packages. Stowing creates none of it. Find the install
step or migration that creates each one; a missing step explains "works here, not
there" better than a broken one.

Do not judge another machine by the local copy of its branch, which is rarely
updated. If the machine cannot be reached, call the cause likely and give the
command that confirms it.

## 2. Write the step

- Put setup in a rerunnable `bin/setup-*` script that skips what is already done.
  Call it from both the installer and the migration, so the two cannot drift apart.
- Scaffold with `bin/migrate-add --no-edit`. A migration must not prompt.
- End every `pkgadd` with `|| exit 1`. A migration's status is that of its last
  command, so a failed install in the middle otherwise counts as done.
- Check first, act only if needed, then run the same check again and fail if it
  still does not pass. Warn, instead of failing, about what a retry cannot fix.
- Before moving a file aside, skip it if `[[ $target -ef $source ]]`: with a parent
  directory linked into the repo, `mv` would move the repo's own file.
- A shipped migration never runs again where it is done. Fix it for machines where
  it is pending, and add a new one that installs only what is missing elsewhere.
- Add a row to `packages/migrations/README.md`.

## 3. Test it

- `bin/dhms-test installer migrations` runs the real `install.sh` and every
  migration in an empty sandbox home. Never run either one directly to test.
  `migrate-run` ignores its arguments, so even `migrate-run --help` starts the
  pending migrations.
- Make each install step fail once (`FAKE_FAIL`) and confirm that no done marker is
  written and that the installer names the failed step and does not reboot.
- Compare the end state with what the installer sets: an old migration can undo a
  newer default.
- Stand-ins accept everything, so they cannot prove that a package installs. For
  repos and signing keys see section 5 of [package-updates.md](package-updates.md).

## 4. Retire old migrations

Prefer deleting migrations that every machine has run over keeping workarounds
for them.

1. Collect evidence per machine: local done markers, the files in its remote
   branch and that branch's last commit date, and what the owner says is installed.
   Keep any you cannot confirm.
2. Move what a fresh install still needs into `packages/scripts/`.
3. Delete the files and their names in READMEs, tests and scripts, then run the
   installer test.
