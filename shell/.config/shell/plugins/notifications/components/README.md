# Notification components

Shared visual pieces used by the notification service, its history replay, and `dhms-notification-send`.

## Contents

| File | Role |
|---|---|
| `NotificationCard.qml` | standalone `BorderSurface` card with icon, summary, body, and a close button on hover; takes `app`, `appIcon`, `summary`, `body`, `image`, `glyph`, `urgency`, `timestamp`, `cornerRadius`, and `fontFamily`, and emits `cardClicked` and `closeRequested` |

The component deliberately contains no service logic: it never writes state, dismisses popups, or touches the notification daemon. It uses `Colors.notifications.*`, `Colors.urgent`, and `Border.surfaceSpec("notifications", ...)` so every caller looks identical.

## Live config

Stowed to `~/.config/shell/plugins/notifications/components/`. Imported by relative path from `../Service.qml` via `import "components"`; no manifest and no `shell.json` entry.

## Integration

`Service.qml` instantiates one card per `popupModel` row, which holds live popups and replayed history alike, and owns the countdown. `dhms-notification-send`'s `-g` flag feeds the `glyph` property, so CLI toasts keep their bell/lock icon without leaking raw markup.

## Generated state

None. The card is read-only with respect to user state.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
