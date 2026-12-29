# shellcheck shell=bash
# test:summary=An interactive shell starts cleanly, with a usable PATH and JAVA_HOME
# test:covers=bash/*

# shellcheck disable=SC2016 # expanded by the shell under test
interactive() {
  sandbox
  ln -s .dhmsDots/bash/.bashrc "$SB_HOME/.bashrc"
  mkdir -p "$SB_HOME/.config"
  ln -s ../.dhmsDots/bash/.config/bash "$SB_HOME/.config/bash"
  fake_script thefuck 'exit 0'
  run bash -ic "$1" 2>"$SB/stderr"
}

test_java_home_is_a_directory() {
  local home
  home=$(interactive 'printf "@%s\n" "${JAVA_HOME:-}"' | sed -n 's/^@//p')
  [[ -z $home || -d $home ]] || fail "JAVA_HOME is not a directory: $home"
}

test_path_has_only_paths() {
  local path entry
  path=$(interactive 'printf "@%s\n" "$PATH"' | sed -n 's/^@//p')
  assert_contains "$path" "/home/tester/.dhmsDots/bin" "our commands are on PATH"
  while IFS= read -rd: entry; do
    [[ $entry == /* ]] || fail "PATH entry is not a path: '$entry'"
  done <<<"$path:"
}

test_modules_load() {
  local out
  out=$(interactive 'type -t gp gcpr compress iso2sd tdl hdl hermes | paste -sd" "')
  assert_eq "$(tail -n 1 <<<"$out")" "function function function function function function function" "module functions"$'\n'"$(cat "$SB/stderr")"
  assert_lacks "$(cat "$SB/stderr")" "command not found" "startup errors"
  assert_lacks "$(cat "$SB/stderr")" "syntax error" "startup errors"
}
