#!/bin/bash

# Claude Code PostToolUse hook: lint the file an Edit/Write just touched and run
# the tests that match it, with bin/dhms-test. Claude sees the result either way.
# Documentation and comments are skipped. A failure is reported (exit 2) but does not undo or block the edit.

repo=$(realpath -- "${CLAUDE_PROJECT_DIR:-$HOME/.dhmsDots}")
file=$(jq -r '.tool_input.file_path // empty')
[[ -n $file ]] || exit 0

# Resolved, so an edit through a stowed link in ~/.config counts too.
file=$(realpath -- "$file" 2>/dev/null) || exit 0
[[ $file == "$repo"/* && $file != "$repo"/.git/* ]] || exit 0

if ! out=$("$repo/bin/dhms-test" --code-only "$file" 2>&1); then
  echo "$out" >&2
  exit 2
fi
[[ $out == "Only documentation"* ]] && exit 0
jq -n --arg out "$out" '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $out}}'
