# shellcheck shell=bash
# test:summary=dhms test runs for code changes, and not for documentation or comments
# test:covers=bin/dhms-test .claude/hooks/* .claude/settings.json

# A small repo with one command and one suite, in the sandbox so that its logs
# stay out of the real /tmp/dhms.
fixture() {
  sandbox
  W="$SB_HOME/repo"
  mkdir -p "$W/bin" "$W/tests/suites" "$W/.claude"
  cp "$REPO"/bin/dhms-{test,lint} "$W/bin/"
  cp -R "$REPO/tests/lib" "$W/tests/"
  cp -R "$REPO/.claude/hooks" "$W/.claude/"
  printf '#!/bin/bash\n# dhms:summary=Demo\n\n# Says hi\necho hi\n' >"$W/bin/demo"
  echo "# Demo" >"$W/README.md"
  printf '# shellcheck shell=bash\n# test:summary=Demo\n# test:covers=bin/demo\ntest_demo() {\n  true\n}\n' >"$W/tests/suites/demo.sh"
  export GIT_CONFIG_GLOBAL=/dev/null
  git -C "$W" init -q
  git -C "$W" add .
  git -C "$W" -c user.name=t -c user.email=t@example.com commit -qm x
}

changed() { run repo/bin/dhms-test "$@" 2>&1; }

test_documentation_runs_nothing() {
  fixture
  echo more >>"$W/README.md"
  assert_contains "$(changed)" "no tests needed" "a changed README"
}

test_comments_run_nothing() {
  fixture
  sed -i 's/^# Says hi/# Says hi to you/' "$W/bin/demo"
  assert_contains "$(changed)" "no tests needed" "a changed comment"
}

test_code_runs_the_tests() {
  fixture
  echo more >>"$W/README.md"
  sed -i 's/^echo hi/echo hello/; s/^# Says hi/# Says hello/' "$W/bin/demo"
  assert_contains "$(changed)" "2 passed, 0 failed" "code next to documentation"
}

# These comments are read by tools, so a mistake in one breaks something.
test_directives_count_as_code() {
  fixture
  sed -i 's/^# dhms:summary=Demo/# dhms:summary=Other/' "$W/bin/demo"
  assert_contains "$(changed)" "2 passed, 0 failed" "a changed dhms: header"
}

test_new_files_are_tested() {
  fixture
  printf '#!/bin/bash\n# Only a comment\n' >"$W/bin/new"
  assert_contains "$(changed)" "1 passed, 0 failed" "a new script"
}

test_naming_a_file_always_runs() {
  fixture
  assert_contains "$(changed bin/demo)" "2 passed, 0 failed" "an unchanged file named by hand"
}

test_claude_hook_skips_documentation() {
  fixture
  echo more >>"$W/README.md"
  echo 'echo more' >>"$W/bin/demo"
  hook() { run CLAUDE_PROJECT_DIR=/home/tester/repo bash -c "echo '{\"tool_input\":{\"file_path\":\"/home/tester/repo/$1\"}}' | bash repo/.claude/hooks/test-edited.sh"; }
  assert_eq "$(hook README.md)" "" "nothing is reported for a README"
  assert_contains "$(hook bin/demo)" "2 passed, 0 failed" "a script is tested"
}
