# shellcheck shell=bash
# test:summary=Migrations run once, retry after a failed install, and never prompt
# test:covers=packages/migrations/* bin/migrate-run bin/migrate-add bin/pkgadd bin/pkgdrop bin/pkg-present bin/pkg-missing

STATE=.local/state/dhms/migrations

fixture() {
  sandbox
  fake xdg-settings xdg-mime herdr pkill update-desktop-database hyprctl helium-browser dhms-shell
}

test_all_migrations_run_on_an_empty_home() {
  local out file
  fixture
  out=$(run migrate-run 2>&1) || fail "$out"
  for file in "$REPO"/packages/migrations/*.sh; do
    [[ -f $SB_HOME/$STATE/${file##*/} ]] || fail "${file##*/} has no done marker"$'\n'"$out"
  done
}

# A migration whose packages did not install must run again next time.
test_failed_install_is_retried() {
  local file name bad=""
  fixture
  run "FAKE_FAIL=^paru -S " migrate-run >/dev/null 2>&1
  for file in "$REPO"/packages/migrations/*.sh; do
    name=${file##*/}
    grep -q '^[^#]*pkgadd ' "$file" || continue
    # Only relevant where opencode-bin is installed.
    [[ $name == 1796196398.sh ]] && continue
    [[ -f $SB_HOME/$STATE/$name ]] && bad+="  $name"$'\n'
  done
  [[ -z $bad ]] || fail "Marked as done although the install failed (add \`|| exit 1\`):"$'\n'"$bad"
  run migrate-run >/dev/null 2>&1 || fail "the second run did not succeed"
}

test_second_run_does_nothing() {
  fixture
  run migrate-run >/dev/null 2>&1
  : >"$CALLS"
  run migrate-run >/dev/null 2>&1 || fail "exit status $?"
  assert_eq "$(calls)" "" "calls when nothing is pending"
}

test_updatedb_runs_once() {
  fixture
  run migrate-run >/dev/null 2>&1
  assert_eq "$(grep -c 'sudo updatedb' "$CALLS")" 1 "updatedb runs"
}

test_skipped_marker_is_respected() {
  local name
  fixture
  name=$(find "$REPO/packages/migrations" -name '*.sh' -printf '%f\n' | sort | head -n 1)
  mkdir -p "$SB_HOME/$STATE/skipped"
  touch "$SB_HOME/$STATE/skipped/$name"
  run migrate-run >/dev/null 2>&1
  [[ ! -f $SB_HOME/$STATE/$name ]] || fail "a skipped migration ran"
}

test_migrate_add_never_reuses_a_file() {
  local first second
  sandbox
  export GIT_CONFIG_GLOBAL=/dev/null
  mkdir -p "$SB/dots/packages/migrations"
  git -C "$SB/dots" init -q
  git -C "$SB/dots" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m x
  SB_MOUNTS+=(--bind "$SB/dots" /home/tester/.dhmsDots)
  first=$(run PATH=/run/repo/bin:/usr/bin migrate-add --no-edit)
  second=$(run PATH=/run/repo/bin:/usr/bin migrate-add --no-edit)
  [[ $first == */packages/migrations/*.sh ]] || fail "no path printed: $first"
  [[ $first != "$second" ]] || fail "the second call returned the first migration: $second"
  assert_eq "$(find "$SB/dots/packages/migrations" -name '*.sh' | wc -l)" 2 "files created"
}

test_every_migration_is_documented() {
  local file
  for file in "$REPO"/packages/migrations/*.sh; do
    grep -q "^| \`${file##*/}\` |" "$REPO/packages/migrations/README.md" ||
      fail "${file##*/} has no row in packages/migrations/README.md"
  done
}

test_migrations_do_not_prompt() {
  local out
  out=$(grep -nE '^[^#]*\b(gum (confirm|choose|input)|read -r?p)\b' "$REPO"/packages/migrations/*.sh)
  assert_eq "$out" "" "migrations run unattended"
}

# The fan migration is board-gated and must stay non-fatal where the module
# or the PWM is absent. The sandbox cannot fake DMI, so guard its shape here;
# test_all_migrations_run_on_an_empty_home covers that it runs.
test_fan_migration_is_board_gated_and_nonfatal() {
  local f="$REPO/packages/migrations/1798734751.sh"
  [[ -f $f ]] || fail "the fan migration (1798734751.sh) is missing"
  grep -q 'B650M Pro RS' "$f" || fail "the fan migration does not gate on the board name"
  grep -q 'etc/modules-load.d/dhms-fan.conf' "$f" || fail "the fan migration does not write the modules-load drop-in"
  grep -q 'nct6775' "$f" || fail "the fan migration does not name the nct6775 module"
  grep -q 'backup=' "$f" || fail "the fan migration does not back up an existing drop-in"
  grep -q 'Warning' "$f" || fail "the fan migration does not warn instead of failing when no PWM appears"
}
