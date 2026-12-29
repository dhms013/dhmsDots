# shellcheck shell=bash disable=SC2016
# test:summary=dhms-update keeps local work safe across the branch switch, and finishes on the right branch
# test:covers=bin/dhms-update

# A checkout on `laptop`, one commit behind main. `cfg` differs between the two.
fixture() {
  sandbox
  fake keyrings pkg-update frmwr-updt migrate-run pkg-check-orphan sudo-keep show-logo \
    dhms-notification-send dhms-shell hyprctl
  export GIT_CONFIG_GLOBAL="$SB_HOME/.gitconfig"
  git config --global user.name t
  git config --global user.email t@example.com
  git config --global init.defaultBranch main
  git config --global advice.detachedHead false
  W="$SB_HOME/work"
  git init -q --bare "$SB_HOME/origin.git"
  git init -q "$W"
  (
    cd "$W" || exit 1
    echo one >shared
    echo base >cfg
    git add .
    git commit -qm base
    git remote add origin ../origin.git
    git checkout -qb laptop
    echo laptop >cfg
    git commit -qam laptop
    git checkout -q main
    echo new >from-main
    git add .
    git commit -qm newer
    git push -q origin main
    git reset -q --hard HEAD~1
    git checkout -q laptop
  ) || fail "fixture"
  SB_MOUNTS+=(--bind "$W" /home/tester/.dhmsDots)
  # The mounted fixture has no bin/, so use the repo's.
  UPDATE=(DHMS_UPDATE_LOG=x PATH=/run/fakes:/run/repo/bin:/usr/bin "FAKE_CHOICE=Go back to laptop")
}

# Make the steps record what the checkout looks like while they run.
SEEN='cd ~/.dhmsDots && echo "${0##*/} sees $(git branch --show-current): cfg=$(<cfg) shared=$(paste -sd+ shared) from-main=$([[ -f from-main ]] && echo yes || echo no)" >>~/calls.log'
watch_steps() {
  fake_script pkg-update "$SEEN"
  fake_script migrate-run "$SEEN"
}

assert_steps_saw() { # <what the checkout looked like>
  assert_contains "$(calls)" "pkg-update sees $1" "pkg-update"
  assert_contains "$(calls)" "migrate-run sees $1" "migrate-run"
}

# Make main and laptop change the same line.
conflict_with_main() {
  git -C "$W" checkout -q main
  echo main >"$W/cfg"
  git -C "$W" commit -qam conflict
  git -C "$W" push -q -f origin main
  git -C "$W" checkout -q laptop
}

branch() { git -C "$W" branch --show-current; }
stashes() { git -C "$W" stash list | wc -l; }

test_clean_checkout_is_rebased() {
  fixture
  run "${UPDATE[@]}" /run/repo/bin/dhms-update || fail "exit status $?"
  assert_eq "$(branch)" laptop "branch after the update"
  [[ -f $W/from-main ]] || fail "laptop was not rebased onto main"
  assert_contains "$(calls)" "pkg-update" "packages are updated"
}

test_staged_changes_survive() {
  local out
  fixture
  echo mine >"$W/added"
  git -C "$W" add added
  out=$(run "${UPDATE[@]}" /run/repo/bin/dhms-update 2>&1)
  assert_eq "$(branch)" laptop "branch after the update"$'\n'"$out"
  [[ -f $W/from-main ]] || fail "laptop was not rebased"$'\n'"$out"
  assert_eq "$(git -C "$W" status --short)" "A  added" "the change is still staged"
  assert_eq "$(stashes)" 0 "nothing is left in the stash"
}

test_edit_to_a_machine_specific_file_survives() {
  local out
  fixture
  echo "laptop edited" >"$W/cfg"
  out=$(run "${UPDATE[@]}" /run/repo/bin/dhms-update 2>&1)
  assert_eq "$(branch)" laptop "branch after the update"$'\n'"$out"
  assert_eq "$(cat "$W/cfg")" "laptop edited" "the local edit is back in the file"$'\n'"$out"
  assert_eq "$(stashes)" 0 "nothing is left in the stash"
}

test_steps_use_the_branch_with_local_edits() {
  fixture
  watch_steps
  echo "laptop edited" >"$W/cfg"
  run "${UPDATE[@]}" /run/repo/bin/dhms-update >/dev/null 2>&1
  assert_steps_saw "laptop: cfg=laptop edited shared=one from-main=yes"
}

test_steps_use_main_when_staying_there() {
  fixture
  watch_steps
  echo edit >>"$W/shared"
  run "${UPDATE[@]}" "FAKE_CHOICE=Stay on main" /run/repo/bin/dhms-update >/dev/null 2>&1
  assert_steps_saw "main: cfg=base shared=one+edit from-main=yes"
}

test_steps_use_the_old_branch_after_a_conflict() {
  fixture
  watch_steps
  conflict_with_main
  echo edit >>"$W/shared"
  run "${UPDATE[@]}" /run/repo/bin/dhms-update >/dev/null 2>&1
  assert_steps_saw "laptop: cfg=laptop shared=one+edit from-main=no"
}

test_edit_that_conflicts_stays_in_the_stash() {
  local out status
  fixture
  watch_steps
  # main changes the same line as the local edit.
  git -C "$W" checkout -q main
  echo main >"$W/shared"
  git -C "$W" commit -qam shared
  git -C "$W" push -q -f origin main
  git -C "$W" checkout -q laptop
  echo mine >"$W/shared"
  out=$(run "${UPDATE[@]}" /run/repo/bin/dhms-update 2>&1)
  status=$?
  assert_steps_saw "laptop: cfg=laptop shared=main from-main=no"
  assert_eq "$status" 1 "exit status"$'\n'"$out"
  assert_eq "$(stashes)" 1 "the edit is kept in the stash"
  assert_eq "$(git -C "$W" show 'stash@{0}:shared')" mine "with its content"
  assert_eq "$(git -C "$W" status --short)" "" "no conflict markers are left"
  assert_contains "$out" "restoring local changes" "the failure is named"
}

test_older_stash_is_not_touched() {
  fixture
  echo old >>"$W/shared"
  git -C "$W" stash push -qm "mine, older"
  run "${UPDATE[@]}" /run/repo/bin/dhms-update >/dev/null 2>&1
  assert_eq "$(stashes)" 1 "the user's own stash is kept"
  assert_eq "$(git -C "$W" status --short)" "" "and not applied"
}

test_conflict_returns_to_the_machine_branch() {
  local out status
  fixture
  conflict_with_main
  echo edit >>"$W/shared"
  out=$(run "${UPDATE[@]}" /run/repo/bin/dhms-update 2>&1)
  status=$?
  assert_eq "$(branch)" laptop "branch after a conflict"$'\n'"$out"
  assert_eq "$(cat "$W/cfg")" laptop "the branch is unchanged"
  assert_eq "$(git -C "$W" status --short)" " M shared" "the local edit is kept"
  assert_contains "$out" conflict "the conflict is reported"
  assert_eq "$status" 1 "exit status"
}

test_staying_on_main_keeps_the_edit() {
  fixture
  echo edit >>"$W/shared"
  run "${UPDATE[@]}" "FAKE_CHOICE=Stay on main" /run/repo/bin/dhms-update >/dev/null 2>&1
  assert_eq "$(branch)" main "branch after the update"
  assert_eq "$(git -C "$W" status --short)" " M shared" "the local edit is kept"
}

test_failed_step_does_not_stop_the_rest() {
  local out status
  fixture
  out=$(run "${UPDATE[@]}" "FAKE_FAIL=^keyrings" /run/repo/bin/dhms-update 2>&1)
  status=$?
  assert_eq "$status" 1 "exit status"
  assert_contains "$(calls)" "migrate-run" "later steps still run"
  assert_contains "$out" "Steps that failed: keyrings" "the failure is named"
}

test_window_tag_uses_the_lua_syntax() {
  fixture
  fake_script hyprctl 'echo "hyprctl $*" >>"$HOME/calls.log"; [[ $1 == activewindow ]] && echo "{\"address\":\"0xabc\"}"; exit 0'
  run "${UPDATE[@]}" /run/repo/bin/dhms-update >/dev/null 2>&1
  assert_contains "$(calls)" 'hl.dsp.window.tag({ tag = "+noidle", window = "address:0xabc" })' "keeps the screen awake"
  assert_contains "$(calls)" 'hl.dsp.window.tag({ tag = "-noidle", window = "address:0xabc" })' "and lets go at the end"
}

test_unknown_argument_starts_nothing() {
  fixture
  ! run "${UPDATE[@]}" /run/repo/bin/dhms-update paln 2>/dev/null || fail "accepted a typo"
  assert_eq "$(calls)" "" "nothing ran"
}
