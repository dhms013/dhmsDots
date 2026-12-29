# Emojis

Searchable emoji overlay (`dhms.emojis`, kind `overlay`) that copies a selected emoji to the clipboard.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.emojis`, kinds `["overlay"]`, `keepLoaded: true`, entry `Emojis.qml` |
| `Emojis.qml` | filter field, grid of cells, keyboard cursor, `open`/`close`/`dismiss`/`toggle` hooks; calls `shell.hide` on dismiss |
| `EmojiSearch.js` | pure JSON parse, query normalization, and keyword filter capped at 1000 results |
| `emojis.json` | in-tree dataset of `{e, k}` (glyph + keywords) loaded with a `FileView` |

## Live config

Stowed to `~/.config/shell/plugins/emojis/`. First-party overlays need no `shell.json` entry; `keepLoaded` loads it at startup and keeps it mounted between summons. `SUPER+E` toggles it from `hypr/.config/hypr/keybindings.lua` via `dhms-shell shell toggle dhms.emojis`.

## Integration

Uses `Colors.menu.*` tokens and `qs.Ui.BorderSurface`, so theming follows the menu surface. Selection is copied with `wl-copy` and confirmed with a notification; the overlay reports its own id to `shell.hide` so the host's open-panel state stays in sync.

## Generated state

None. The dataset is shipped in-tree and read-only.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
