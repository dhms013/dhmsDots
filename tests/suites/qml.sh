# shellcheck shell=bash
# test:summary=The QML lint state holds and the typed component contracts resolve
# test:covers=.qmllint.ini shell/.config/shell/*

# The repo lint campaign converted every fixable warning to real code and left
# .qmllint.ini disabling exactly the checks qmllint cannot satisfy (its gaps
# are documented in the ini and were each reproduced minimally). These tests
# guard that state against drift: a new disabled check would hide warnings the
# campaign proved fixable, and the typed contracts (Style/Colors groups,
# BarSurface) are exactly what the disabled missing-property check would stop
# catching, so they are re-checked with all checks on.

QMLLINT=/usr/lib/qt6/bin/qmllint
QT6_QMLDIR=/usr/lib/qt6/qml

# qmllint needs Quickshell's modules and a directory holding qs -> the shell
# tree; without the import roots some files make it spin and qs.* types do not
# resolve. Same setup bin/dhms-lint uses. Prints the root; caller removes it.
qml_import_root() {
  local root
  root=$(mktemp -d) || fail "no scratch directory"
  ln -s "$REPO/shell/.config/shell" "$root/qs" || fail "could not link the qs import root"
  printf '%s' "$root"
}

require_qmllint() {
  [[ -x $QMLLINT ]] || skip "Qt 6 qmllint not installed"
}

# The ini must disable exactly the five documented checks, all as disable.
test_qmllint_ini_disables_exactly_documented_checks() {
  local ini="$REPO/.qmllint.ini" disabled bad
  [[ -f $ini ]] || fail "no .qmllint.ini in the repo root"
  disabled=$(grep -E '^[A-Za-z][A-Za-z0-9]*=' "$ini" | cut -d= -f1 | sort | tr '\n' ' ')
  assert_eq "$disabled" "ImportFailure MissingProperty UncreatableType UnqualifiedAccess UnresolvedType " \
    "disabled qmllint checks"
  bad=$(grep -E '^[A-Za-z][A-Za-z0-9]*=' "$ini" | grep -v '=disable$')
  assert_eq "$bad" "" "checks set to a severity other than disable"
}

# The ini is found by walking up from the linted file, not from the cwd.
# network/Panel.qml warns without the ini and is clean with it, so a clean
# run from another cwd proves discovery still works.
test_qmllint_finds_ini_from_other_cwds() {
  require_qmllint
  local root target cwd out status
  root=$(qml_import_root)
  target="$REPO/shell/.config/shell/plugins/panels/network/Panel.qml"
  for cwd in "$REPO" "$REPO/tests" /; do
    out=$(cd "$cwd" && timeout 30 "$QMLLINT" --max-warnings=0 \
      -I "$QT6_QMLDIR" -I "$root" "$target" 2>&1)
    status=$?
    if (( status != 0 )); then
      rm -rf "$root"
      fail "qmllint exited $status from $cwd"$'\n'"$out"
    fi
  done
  rm -rf "$root"
}

# The ini disables missing-property, which is the check that catches a typo in
# the typed Style/Colors groups or in the BarSurface contract. Run with all
# checks on and filter to those types: any hit is a real contract gap.
test_typed_group_and_contract_members_resolve() {
  require_qmllint
  local root out
  root=$(qml_import_root)
  out=$(git -C "$REPO" ls-files shell/.config/shell \
        | grep '\.qml$' \
        | xargs -r timeout 120 "$QMLLINT" --ignore-settings \
            -I "$QT6_QMLDIR" -I "$root" 2>&1 \
        | grep -E 'not found on type "(SpacingGroup|FontGroup|BarGroup|PopupsGroup|TooltipGroup|NotificationsGroup|MenuGroup|PolkitGroup|LockGroup|ImagePickerGroup|BarSurface)"')
  rm -rf "$root"
  assert_eq "$out" "" "references to members the typed groups do not declare"
}

# BarSurface is resolved by name at runtime; an unregistered type fails the
# whole shell at load, not just one file.
test_bar_surface_is_registered_in_qmldir() {
  local qmldir="$REPO/shell/.config/shell/Commons/qmldir"
  [[ -f "$REPO/shell/.config/shell/Commons/BarSurface.qml" ]] || fail "Commons/BarSurface.qml is missing"
  grep -q '^BarSurface 1\.0 BarSurface\.qml$' "$qmldir" || fail "Commons/qmldir does not register BarSurface"
}

# BarSurface's internals-backed functions are hooks: Bar.qml must assign a
# closure for each, or the contract function silently returns null/false/[]
# and widgets misbehave with no error anywhere.
test_bar_surface_hooks_are_assigned_by_the_bar() {
  local surface="$REPO/shell/.config/shell/Commons/BarSurface.qml"
  local bar="$REPO/shell/.config/shell/plugins/bar/Bar.qml"
  local hooks h missing=""
  hooks=$(grep -oE 'property var [A-Za-z]+Fn: null' "$surface" | awk '{print $3}' | tr -d ':')
  [[ -n $hooks ]] || fail "BarSurface declares no hooks — this test is outdated"
  for h in $hooks; do
    grep -q "$h:" "$bar" || missing+="  $h"$'\n'
  done
  [[ -z $missing ]] || fail "Bar.qml does not assign these BarSurface hooks:"$'\n'"$missing"
}

# A file with the Bound pragma gives its delegates no model context: a
# delegate still reading modelData/index/model.* from context loses its model
# at runtime, and the ini's UnqualifiedAccess disable hides exactly that.
# Resolve every unqualified warning's identifier and flag the context names.
test_pragma_files_have_no_context_model_access() {
  require_qmllint
  local root f out wline wcol src ident bad=""
  root=$(qml_import_root)
  while read -r f; do
    out=$(timeout 60 "$QMLLINT" --ignore-settings -I "$QT6_QMLDIR" -I "$root" "$REPO/$f" 2>&1)
    while read -r wline wcol; do
      src=$(sed -n "${wline}p" "$REPO/$f")
      ident=$(printf '%s' "$src" | cut -c"${wcol}"- | grep -oE '^[A-Za-z_][A-Za-z0-9_.]*' | head -1)
      case "$ident" in
        modelData|index|model.*) bad+="$f:$wline: $ident"$'\n' ;;
      esac
    done < <(printf '%s\n' "$out" | grep '\[unqualified\]' \
             | sed -nE 's/^Warning: .*\.qml:([0-9]+):([0-9]+):.*/\1 \2/p')
  done < <(git -C "$REPO" ls-files shell/.config/shell \
            | grep '\.qml$' \
            | xargs grep -l '^pragma ComponentBehavior: Bound')
  rm -rf "$root"
  [[ -z $bad ]] || fail "pragma'd files with context model access (delegates would lose their model):"$'\n'"$bad"
}