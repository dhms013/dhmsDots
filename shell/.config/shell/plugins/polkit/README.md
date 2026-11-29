# Polkit agent

Theme-aware Polkit GUI agent (`dhms.polkit`, kind `service`) that replaces the default text agent with a shell-native prompt.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.polkit`, kinds `["service"]`, `keepLoaded: true`, entry `PolkitAgent.qml` |
| `PolkitAgent.qml` | registers the `Quickshell.Services.Polkit` agent, renders the auth dialog, drives password/fingerprint flows, and owns layer namespace `dhms-polkit` |
| `PolkitModel.js` | pure helpers for fingerprint-prompt detection, `/etc/pam.d/polkit-1` parsing, and authorization labels |

## Live config

Stowed to `~/.config/shell/plugins/polkit/`. First-party services mount at startup; disable with `disabledPlugins[]`. No `shell.json` entry. Colors come from the `[polkit]` section of `~/.config/themes/current/theme/shell.toml` via `Colors.polkit.*`, with a watched override in `~/.config/dhms/shell.toml`.

## Integration

The agent registers with Polkit at startup and warns if another agent is already registered. Fingerprint is used when `pam_fprintd.so` is present in the PAM stack, the lid is open, and PAM asks for it; a closed lid or a password prompt switches to the password field. Failed authentication flashes the border and shakes the card.

## Generated state

None owned here. PAM configuration is read from `/etc/pam.d/polkit-1`; flow/error state lives only in memory.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
