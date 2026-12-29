# shellcheck shell=bash
# test:summary=Every theme renders completely, and theme commands refuse bad input
# test:covers=themes/* bin/theme-template bin/dhms-theme-render bin/theme-install bin/dhms-git-url-check bin/theme-browser bin/theme-current

test_every_theme_renders() {
  local theme name out bad=""
  sandbox
  link_themes
  for theme in "$REPO"/themes/.config/themes/themeLists/*/; do
    name=$(basename "$theme")
    out=$(run dhms-theme-render "$name" "out/$name" 2>&1) ||
      bad+="$name: exit status $? $out"$'\n'
    [[ -z $out ]] || bad+="$name: $out"$'\n'
    # Rendered files only: links lead to files the theme ships itself.
    out=$(find "$SB_HOME/out/$name" -maxdepth 1 -type f -exec grep -Hno '{{[^}]*}}' {} + | head -n 5)
    [[ -z $out ]] || bad+="$name has unfilled placeholders: $out"$'\n'
    jq empty "$SB_HOME/out/$name/dhms-palette.json" 2>/dev/null || bad+="$name: dhms-palette.json is not valid JSON"$'\n'
    luac -p "$SB_HOME/out/$name/gum_env.lua" 2>/dev/null || bad+="$name: gum_env.lua is not valid Lua"$'\n'
  done
  [[ -z $bad ]] || fail "$bad"
}

test_render_rejects_paths() {
  sandbox
  link_themes
  ! run dhms-theme-render ../../etc out 2>/dev/null || fail "accepted a path as a theme name"
}

test_theme_install_checks_the_url() {
  local out
  sandbox
  fake git gh theme-set dhms-theme-switcher
  out=$(run FAKE_CHOICE=Delete theme-install 'ext::sh -c id/evil-theme' 2>&1) && fail "accepted ext::"
  assert_lacks "$(calls)" "git clone" "git must not see the URL"
}

test_git_url_check() {
  local url
  for url in https://github.com/a/b.git git@github.com:a/b.git ssh://git@host/a.git /home/me/theme; do
    "$REPO/bin/dhms-git-url-check" "$url" 2>/dev/null || fail "refused $url"
  done
  for url in 'ext::sh -c id' ext://x --upload-pack=x fd::3 ''; do
    ! "$REPO/bin/dhms-git-url-check" "$url" 2>/dev/null || fail "accepted '$url'"
  done
}
