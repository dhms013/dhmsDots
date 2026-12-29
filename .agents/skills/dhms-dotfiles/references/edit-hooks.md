# Hooks that test an agent's edit

`bin/dhms-test --code-only <file>` holds the logic: lint, matching tests, and
nothing for Markdown or plain comments. Each hook only finds the edited file, calls
it and returns the output, also on success, so the agent can report the counts.

| Agent | File | Mechanism |
|---|---|---|
| Claude Code | `.claude/settings.json`, `.claude/hooks/test-edited.sh` | `PostToolUse`. Path in `.tool_input.file_path` on stdin. Exit 2 with stderr reports a failure without undoing the edit; on success print `hookSpecificOutput.additionalContext` |
| OpenCode v2 | `.opencode/plugins/dhms-test.js` | `export default { id, async setup(ctx) { await ctx.tool.hook("execute.after", fn) } }`. Path in `event.input.path`; add a text part to `event.result.content` |
| Others | `AGENTS.md` | The rule to run `dhms test` after the last code edit |

- OpenCode v2 ignores hooks returned from a v1 `server()` function without any
  error, so an old plugin looks installed and never runs. If a hook stays silent,
  log `JSON.stringify(event)` from a small probe plugin and write the real one from
  the shape you see.
- Resolve the edited path with `realpath`: an edit through a stowed `~/.config`
  link is an edit to the repo.
- Keep the hook's timeout above the slowest matching run.

## Prove that it fires

1. Work in a scratch clone with the changed files copied in.
2. Call the hook script directly with a sample payload for a passing edit, a
   failing edit and a README edit.
3. Run each agent for real: ask for one edit, forbid commands, and have it quote
   the `Results:` line it received or say NONE. A plugin that loads is no proof that
   its output reaches the model.
4. Remove the clone and check for leftover agent processes.
