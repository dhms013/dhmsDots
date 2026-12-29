# Notifications

Freedesktop notification service (`dhms.notifications`, kind `service`) that owns the notification daemon, on-screen popups, and durable history for the shell.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.notifications`, kinds `["service"]`, `keepLoaded: true`, entry `Service.qml` |
| `Service.qml` | receives/tracks notifications, DND bypass rules, popup lifecycle, history replay, image persistence, and the `notifications` IPC target |
| `NotificationLogic.js` | pure snapshot/parse/filter helpers; browser-specific body sanitizing and DND bypass |
| `components/NotificationCard.qml` | presentational card used by popups, history, and `dhms-notification-send` action toasts |

IPC methods include `dndState`, `toggleDnd`, `setDnd`, `isDnd`, `showHistory`, `clear`, `dismissAll`, `dismissOne`, `dismiss`, `invokeLast`, and `ping`.

## Live config

Stowed to `~/.config/shell/plugins/notifications/`. First-party services mount at startup; disable with `disabledPlugins[]`. No `shell.json` entry is needed. Popups render only on the focused monitor and clear the bar only when it sits on the top or right edge; the bar indicator `Dnd.qml` reads and toggles this service.

## Integration

`dhms-notification-send` sends user-action toasts through the same card component, and `dhms-shell notifications ...` forwards to the IPC target. Clicking a popup runs its `--exec` command or default action, else focuses the sender's window; right-click dismisses it. `PersistentProperties { reloadableId: "dhms-notifications" }` preserves DND across in-process QML reloads.

## Generated state

`~/.local/state/dhms/notifications.json` holds the `dnd` preference. Live popups are one JSON file each in `~/.local/state/dhms/notifications/`; expired/dismissed entries move to `.../history/` (trimmed to `historyLimit`, 10) with image copies in `.../images/`. Notifications silenced by DND go straight to history, except transient, `notify-send`, and `dhms-action` ones.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
