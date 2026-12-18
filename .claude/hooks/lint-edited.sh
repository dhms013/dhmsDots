#!/bin/bash

# Claude Code PostToolUse hook: lint the file an Edit/Write just touched with
# bin/dhms-lint. Exit 2 sends the failure back to Claude; it never blocks.

repo="${CLAUDE_PROJECT_DIR:-$HOME/.dhmsDots}"
file=$(jq -r '.tool_input.file_path // empty')

[[ -n $file && $file == "$repo"/* ]] || exit 0

if ! out=$("$repo/bin/dhms-lint" "$file" 2>&1); then
  echo "$out" >&2
  exit 2
fi
exit 0
