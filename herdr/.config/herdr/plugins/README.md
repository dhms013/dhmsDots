# herdr plugins

Local, file-based herdr plugins live here. Herdr registers them in the runtime
`../plugins.json` and executes their event commands; there is no separate
plugin checkout under `$HOME`.

## Contents

| Path | Role |
| --- | --- |
| [`agent-toasts/`](agent-toasts/README.md) | tracked local plugin: agent done/blocked toasts |
| `config/` | per-plugin runtime settings directory (machine-local, not tracked) |

The manifest declares `id = "dhms.agent-toasts"`, version `0.1.0`,
`min_herdr_version = "0.9.1"`, and one event: `pane.agent_status_changed` →
`bash notify.sh`. Herdr copies that registration into `../plugins.json` with
absolute `manifest_path`/`plugin_root` pointing at this checkout, so the
registry must be regenerated on a new machine:
[`bin/setup-herdr`](../../../../bin/setup-herdr) does that. Stowing alone does not
register a plugin.

## Live config

`herdr/.config/herdr/plugins/...` → `~/.config/herdr/plugins/...` via
`stow --no-folding` in `packages/scripts/dotfiles.sh`. Each tracked plugin file
is its own link inside a real directory; `config/` is runtime state that exists
only in `~/.config/herdr/plugins/`, never in this tree.

## Integration

- `../config.toml` disables herdr's built-in toasts so this plugin is the only
  source of agent completion notices.
- `notify.sh` calls `herdr agent list`, `herdr tab list`, `herdr workspace list`,
  and [`bin/dhms-notification-send`](../../../../bin/dhms-notification-send).
- `bin/dhms-theme-live` repaints herdr on palette preview; no plugin change is
  involved.

## Generated state

`config/<plugin-id>/` is reserved for settings herdr writes at runtime. It is
currently empty; the agent-toasts hook keeps its locks and dedup markers under
`$XDG_STATE_HOME/herdr/plugins/dhms.agent-toasts` instead.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
