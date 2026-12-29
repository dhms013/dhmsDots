# Lock screen

Session-lock service (`dhms.lock`, kind `service`) built on Quickshell's native `WlSessionLock`, with separate password and fingerprint PAM flows.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.lock`, kinds `["service"]`, `keepLoaded: true`, entry `Service.qml` |
| `Service.qml` | lock request/screen stabilization, PAM `dhms-lock-password` and `dhms-lock-fingerprint`, stranded-lock recovery, background handling, display blanking after 30s without input, `lock` IPC target |
| `LockView.qml` | presentational surface: clock/date, password dots with clipping-aware scaling, fingerprint slot, error state, submit/wake signals |

IPC methods are `lock`, `isLocked`, `status`, `preview`, and `hidePreview`.

## Live config

Stowed to `~/.config/shell/plugins/lock/`. First-party services mount at startup; disable with `disabledPlugins[]`. No `shell.json` entry is needed. `SUPER+CTRL+L` runs `dhms-lock` from `hypr/.config/hypr/keybindings.lua`; idle locking itself is system hypridle, not this plugin.

## Integration

Background comes from `~/.config/themes/current/background`, colors from `Colors.lock.*`, fonts from `Style`; the password field has square corners. Fingerprint availability is detected from `/etc/pam.d/dhms-lock-fingerprint` plus `fprintd-list`. `dhms-hyprland-session-locked` asks Hyprland whether a lock left by an earlier shell is still held, so the service can take it over. Blanking runs `dhms-brightness-keyboard off` and `dhms-brightness-display off`; input and unlock run `dhms-system-wake`.

## Generated state

No files owned here. Lock events go to the shell log, and `status` returns the last one; `/etc/pam.d/dhms-lock-*` are system files written by `dhms-apply-lock-pam`, not by this plugin. Lock state is in memory and deliberately recomputed from live session state.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
