# Shell default config

Fallback values for the dhms shell. The shell uses `shell.json` here verbatim when there is no valid `~/.config/shell/shell.json`. The repo tracks and stows one (`../shell.json`), so these values only apply when that file is missing or invalid.

## Contents

| File | Role |
|---|---|
| `shell.json` | `version: 1` defaults: bar position/`centerAnchor`/layout, `menu.maxRows`, `idle.screensaver`/`idle.lock`, empty `plugins` and `disabledPlugins` |
| `launcher.hides` | desktop-entry ids hidden from the app library (read and written by `services/AppLibrary.qml`) |

## Live config

Stowed to `~/.config/shell/config/`. `shell.qml` watches `shell.json` with `watchChanges: true` and falls back to a built-in bar layout if it is unreadable. Once `~/.config/shell/shell.json` exists and parses with `version: 1`, it replaces these defaults entirely — no deep merge. `launcher.hides` is watched at the stowed path; it is not a shell.json setting. `dhms-shell app-library hide <id>` adds an entry to it.

## Integration

The `bar` subtree feeds the bar engine and its widget entries; `menu.maxRows` clamps the menu card; no code reads the `idle` values: idle timeouts are set in `hypr/.config/hypr/hypridle.conf`. `dhms-shell shell reloadConfig` re-reads the user file, and `applyTheme` changes colors only, never this JSON.

## Generated state

Bar gestures and IPC (`moveBarWidget`, `setBarWidget`, `enablePlugin`) write to `~/.config/shell/shell.json`, not to this file. User-installed plugin sources live under `~/.config/dhms/plugins/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
