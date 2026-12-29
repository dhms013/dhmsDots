# herdr config

`config.toml` and the plugin sources in `plugins/` are tracked here. Herdr itself
writes the registry, logs, sockets, and session state into `~/.config/herdr` at
runtime; the table lists those files as untracked. The
shipped settings mirror the old tmux layout so keybinds carry over.

## Contents

| Path | Role |
| --- | --- |
| `config.toml` | tracked settings: theme, terminal cwd, toast delivery, keys, UI |
| `plugins.json` | runtime registry of enabled plugins (untracked) |
| `.plugins.lock` | plugin-manager lock (untracked) |
| `release-notes.json` | herdr's cached release notes (untracked) |
| `session.json`, `sessions/`, `session-snapshots/` | live workspace/tab/pane state (untracked) |
| `herdr-client.log`, `herdr-server.log` | runtime logs (untracked) |
| `herdr-client.sock`, `herdr.sock` | runtime sockets (untracked) |
| [`plugins/`](plugins/README.md) | local plugin sources and plugin config state |

`config.toml` uses `ctrl+space` as prefix, `theme.name = "terminal"` with
`panel_bg = "reset"`, `terminal.new_cwd = "follow"`, and sets
`ui.toast.delivery = "off"` in favour of the plugin in
[`plugins/agent-toasts/`](plugins/agent-toasts/README.md). Sessions map to
workspaces, windows to tabs, panes to panes.

## Live config

`packages/scripts/dotfiles.sh` stows `herdr` with `stow --no-folding`: each
tracked file under `herdr/.config/herdr/...` becomes its own link in
`~/.config/herdr/...`. The directories stay real, so the files herdr creates at
runtime (registry, logs, sockets, sessions, `plugins/config/`) remain
machine-local in `~/.config/herdr` and never enter this working tree.

## Integration

- [`bin/dhms-terminal-open`](../../../bin/dhms-terminal-open) asks `herdr pane current`
  for the focused pane's cwd before opening a foot window.
- `bin/dhms-theme-live` sends `SIGWINCH` to herdr on theme preview so the TUI
  repaints against the new terminal palette.
- The agent-toasts plugin sends precise completion notices through
  `dhms-notification-send`; sound stays independent of toast delivery.

## Generated state

| Artifact | Written by | Note |
| --- | --- | --- |
| `plugins.json` | herdr plugin manager | carries absolute `manifest_path`/`plugin_root` for this machine |
| `session*.json`, `sessions/`, `session-snapshots/` | herdr | live layout and snapshots, not portable |
| `*.log`, `*.sock`, `.plugins.lock` | herdr | logs, sockets, lock; never edit |

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
