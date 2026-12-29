# Clipboard

Fullscreen clipboard history overlay (`dhms.clipboard`, kind `overlay`) that keeps text and image entries across shell restarts.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.clipboard`, kinds `["overlay"]`, `keepLoaded: true`, entry `Clipboard.qml` |
| `Clipboard.qml` | searchable history UI, two `wl-paste --watch` watchers, paste/copy/open/delete/clear actions, `open`/`close`/`toggle` hooks |
| `ClipboardHistory.js` | pure normalize/parse/dedupe/remove helpers for entries (`{type:"text",text}` or `{type:"image",path,mime,capturedAt}`) |
| `capture.sh` | invoked by `wl-paste` with the MIME as `$1`; skips password-manager hints and `CLIPBOARD_STATE=sensitive`, writes a JSON entry on stdout |

## Live config

Stowed to `~/.config/shell/plugins/clipboard/`. First-party overlays are enabled unless listed in `disabledPlugins[]`; `keepLoaded` loads this one at startup, so the watchers run before the first summon. No `shell.json` entry is needed. `SUPER+ALT+V` toggles it via `dhms-shell shell toggle dhms.clipboard` in `hypr/.config/hypr/keybindings.lua`.

## Integration

Uses `Colors.menu.*` surface tokens and `qs.Ui` components; paste and copy go through `dhms-clipboard-paste-text` and `dhms-clipboard-paste-file`, which use `wl-copy`; open runs `dhms-clipboard-open`. The watchers are started with `setpriv --pdeathsig TERM`, stale watchers from a previous shell are killed at startup, and a watcher that exits is restarted after 1s.

## Generated state

`~/.local/state/dhms/clipboard-history.json` (capped at 500 entries, watched) and image payloads in `~/.local/state/dhms/clipboard-images/` named by SHA-256.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
