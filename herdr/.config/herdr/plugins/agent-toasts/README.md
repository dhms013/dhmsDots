# agent-toasts plugin

Turns herdr agent status events into desktop notifications that name the exact
agent and chat session, instead of herdr's generic "<agent-kind> finished" toast.

## Contents

| File | Role |
| --- | --- |
| `herdr-plugin.toml` | manifest: id `dhms.agent-toasts`, `pane.agent_status_changed` → `bash notify.sh` |
| `notify.sh` | event filter, dedup, focus check, notification delivery |
| `session-title.sh` | resolves the exact chat title from Codex/OpenCode metadata or the Claude Code terminal title |

`notify.sh` reads `HERDR_PLUGIN_EVENT_JSON`, accepts only `done` (unseen
completion → "finished") and `blocked` ("needs attention"), re-reads
`herdr agent list` for the source pane, sleeps one second to match
`ui.toast.delay_seconds`, then serialises per terminal with `flock`.

It suppresses a notice when the foot window is Hyprland's active window and the
agent's tab is the focused workspace's active tab. It never substitutes a
fallback title: a missing tab label or unresolved chat identity is an error, and
only a successful `dhms-notification-send` writes the dedup marker.

`session-title.sh` reads Codex titles from `session_index.jsonl` or the newest
`state_*.sqlite` (read-only), and OpenCode titles from `opencode.db` or an
`OC | ` terminal title, and Claude Code titles from its own terminal title
(herdr strips the status glyph). It reads only the matched session's metadata.

## Live config

`herdr/.config/herdr/plugins/agent-toasts/...` →
`~/.config/herdr/plugins/agent-toasts/...` via stow. Registration goes through
the runtime `../../plugins.json`; the manifest is the source, not the registry.

## Integration

- `../../config.toml` sets `[ui.toast] delivery = "off"` so these are the only
  agent toasts; sound is independent.
- Uses `jq`, `sqlite3`, `hyprctl`, the `herdr` CLI, and
  [`bin/dhms-notification-send`](../../../../../bin/dhms-notification-send).
- Hooks run as the user; no sudo or installer involvement.

## Generated state

| Artifact | Location | Purpose |
| --- | --- | --- |
| `$key.lock` | `$XDG_STATE_HOME/herdr/plugins/dhms.agent-toasts` | serialises hook runs per socket + terminal |
| `$key.sent` | same | generation marker; prevents duplicate notices |

Herdr 0.9.1 has no `completion_seq`, so `done` is the only reliable completion
event; `idle` means viewed or startup and is ignored.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
