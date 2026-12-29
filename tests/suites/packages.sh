# shellcheck shell=bash disable=SC2016
# test:summary=pkg-update takes every package only from its own source
# test:covers=bin/pkg-update

# Installed: core-lib (Arch), omapp (omarchy), extra-old (Arch, newer in omarchy),
# paru (local build, in the AUR), mine (local build, nowhere else).
fixture() {
  sandbox
  fake checkupdates
  fake_script pacman 'case "$*" in
    -Qi) row() { printf "Name            : %s\nVersion         : %s\nPackager        : %s\nValidated By    : %s\n\n" "$@"; }
      row core-lib 1-1 "A <a@archlinux.org>" Signature
      row extra-old 1-1 "A <a@archlinux.org>" Signature
      row omapp 1-1 "O <o@omarchy.org>" Signature
      row paru 1-1 "Unknown Packager" None
      row mine 1-1 "Unknown Packager" None ;;
    *-Sl) printf "%s\n" "core core-lib 2-1" "extra extra-old 1-1" "extra omapp 9-1" "omarchy omapp 2-1" "omarchy extra-old 5-1" "omarchy paru 7-1" ;;
  esac'
  fake_script pacman-conf 'exit 0'
  fake_script curl '[[ -n ${AUR_DOWN:-} ]] && exit 7; echo "{\"results\":[{\"Name\":\"paru\",\"Version\":\"3-1\"}]}"'
  fake_script paru 'exit 1'
}

test_plan_respects_sources() {
  local out
  fixture
  out=$(run pkg-update --plan --tsv) || fail "exit status $?"$'\n'"$out"
  assert_contains "$out" $'update\tcore-lib\t1-1\t2-1\tcore' "an Arch package"
  assert_contains "$out" $'update\tomapp\t1-1\t2-1\tomarchy' "stays on omarchy although extra has 9-1"
  assert_contains "$out" $'update\tparu\t1-1\t3-1\tAUR' "a local build follows the AUR, not omarchy"
  assert_lacks "$out" "extra-old" "stays on extra although omarchy has 5-1"
  assert_lacks "$out" "mine" "an unknown local build is left alone"
  assert_eq "$(tail -n 1 <<<"$out")" "done" "last line"
}

test_plan_with_the_aur_down() {
  local out
  fixture
  out=$(run AUR_DOWN=1 pkg-update --plan --tsv)
  assert_contains "$out" $'update\tcore-lib' "repo updates are still listed"
  assert_lacks "$out" $'\tparu\t' "paru is not moved to another source"
  assert_eq "$(tail -n 1 <<<"$out")" "incomplete" "last line"
}

test_plan_changes_nothing() {
  fixture
  run pkg-update --plan --tsv >/dev/null
  assert_lacks "$(calls)" "sudo" "--plan needs no root"
  [[ ! -e $SB_HOME/.local/state/dhms/package-sources ]] || fail "--plan saved package sources"
}
