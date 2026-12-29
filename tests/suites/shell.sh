# shellcheck shell=bash
# test:summary=Shell plugins are well-formed and their logic gives the right answers
# test:covers=shell/* bin/dhms-plugin-*

test_first_party_manifests() {
  local out
  cd "$REPO/shell/.config/shell/plugins" || exit 1
  out=$(find . -name '*manifest.json' | while read -r file; do
    jq -r --arg file "$file" '
      {bar: "bar", "bar-widget": "barWidget", menu: "menu", overlay: "overlay", panel: "panel", service: "service"} as $keys
      | (if .schemaVersion != 1 then "\($file): schemaVersion" else empty end),
        (if (.id // "" | startswith("dhms.") | not) then "\($file): id must start with dhms." else empty end),
        (. as $m | .kinds[] | select($keys[.] and ($m.entryPoints[$keys[.]] == null)) | "\($file): kind \(.) has no entry point")
    ' "$file" || echo "$file: invalid JSON"
    jq -r '.entryPoints[]' "$file" | while read -r entry; do
      [[ -f $(dirname "$file")/$entry ]] || echo "$file: $entry does not exist"
    done
  done)
  assert_eq "$out" "" "manifest problems"
  assert_eq "$(find . -name '*manifest.json' -exec jq -r .id {} + | sort | uniq -d)" "" "duplicate plugin ids"
}

test_plugin_validate() {
  local dir="$DHMS_TEST_WORK/plugin.$$" manifest
  manifest='{"schemaVersion":1,"id":"me.x","name":"X","version":"1","kinds":["panel"],"entryPoints":{"panel":"P.qml"}}'
  mkdir -p "$dir"
  touch "$dir/P.qml"
  check() { jq "$1" <<<"$manifest" >"$dir/manifest.json" && "$REPO/bin/dhms-plugin-validate" "$dir" >/dev/null 2>&1; }
  check . || fail "refused a valid plugin"
  ! check '.id = "dhms.x"' || fail "accepted a reserved id"
  ! check '.schemaVersion = "1"' || fail "accepted a string schemaVersion"
  ! check '.entryPoints.panel = "../P.qml"' || fail "accepted a path outside the plugin"
  ! check '.entryPoints = {menu: "P.qml"}' || fail "accepted a kind without its entry point"
  ln -s /etc/passwd "$dir/link"
  ! check . || fail "accepted a symlink"
}

test_plugin_add_checks_the_url() {
  sandbox
  fake git dhms-shell
  ! run dhms-plugin-add 'ext::sh -c id' --yes 2>/dev/null || fail "accepted ext::"
  assert_lacks "$(calls)" "git clone" "git must not see the URL"
}

js() {
  command -v node >/dev/null || skip "node is not installed"
  node "$REPO/tests/lib/models.cjs" "$REPO/shell/.config/shell" "$1"
}

test_js_all_models_load() { js load; }
test_js_calculator() { js calculator; }
test_js_app_search() { js appSearch; }
test_js_battery() { js battery; }
test_js_monitor_scales() { js monitor; }
test_js_notifications() { js notifications; }
test_js_clipboard() { js clipboard; }
test_js_wifi() { js wifi; }
test_js_menu() { js menu; }
test_js_osd() { js osd; }

# The menu silently opens its first page for an id it does not know.
test_opened_menus_exist() {
  local missing="" id known
  cd "$REPO" || exit 1
  known=$(sed 's/^[[:space:]]*\/\/.*//' shell/.config/shell/plugins/menu/menu.jsonc | grep -oP '^\s*"\K[a-z.-]+(?=": \{)|^\s+"\K[a-z-]+(?=",?$)')
  while IFS= read -r id; do
    [[ $id == root ]] || grep -qxF -- "$id" <<<"$known" || missing+="  $id"$'\n'
  done < <(git grep -h '"menu' -- bin hypr shell ':!*.md' | grep -vE '^\s*(//|#|--)' |
    grep -oP '\{\\?"menu\\?":\s*\\?"\K[a-z.-]+' | sort -u)
  assert_eq "$missing" "" "menus that are opened but not in menu.jsonc"
}

# Bar.showTooltip() only shows for a target that says it is hovered.
test_tooltip_targets_report_hover() {
  local file missing=""
  while IFS= read -r file; do
    grep -q 'tooltipHovered' "$file" || missing+="  ${file#"$REPO/"}"$'\n'
  done < <(grep -rl 'showTooltip(root,' "$REPO/shell/.config/shell/plugins" --include='*.qml')
  assert_eq "$missing" "" "their tooltip never shows"
}

test_power_profile_choices_are_saved() {
  assert_eq "$(grep -rln 'powerprofilesctl set' "$REPO/shell" "$REPO/bin" "$REPO/hypr")" "$REPO/bin/dhms-powerprofiles-set" \
    "only dhms-powerprofiles-set remembers the choice"
}
