# dhms menu

Command menu plugin (`dhms.menu`, kinds `menu` + `bar-widget`) hosted inside `dhms-shell` instead of a second Quickshell process.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.menu`, `keepLoaded: true`, menu entry `Menu.qml`, bar widget entry `BarWidget.qml` |
| `Menu.qml` | route surface, search/dmenu modes, providers, calculator path, batched `when:`/`checked:`/`disabled:` bash evaluation, `action:` execution via `execDetached` |
| `menu.jsonc` | single in-tree definition: dotted ids imply hierarchy, `action`/`target` infer kind (submenu otherwise), `provider` fills a submenu, optional `icon`, `aliases`, `when`, `checked`, `disabled`, `hidden` |
| `MenuModel.js` | JSONC stripping, normalization, alias/merge, provider-row, search and guard-script helpers |
| `Calculator.js` | arithmetic tokenizer/parser for `=` queries in the `apps` view; no JS `eval` |
| `BarWidget.qml` | bar launcher: left toggles `{menu:"root"}`, right runs `xdg-terminal-exec` |

## Live config

Stowed to `~/.config/shell/plugins/menu/`. The menu is a first-party `menu` plugin: `keepLoaded` mounts it for the shell session, and it needs no `shell.json` entry. The optional top-level `menu.maxRows` in `shell.json` caps the visible rows. The `dhms.menu` bar-widget entry is optional and configured inline in `bar.layout`. `SUPER+ALT+SPACE` opens the custom menu; `SUPER+SPACE` routes to the hidden `apps` view and `SUPER+ESCAPE` to `system`.

## Integration

`dhms-shell shell toggle dhms.menu '{"menu":"root"}'` is the keybind path; providers such as `apps`, `dns`, `docker`, `fan`, `power-profiles`, and `tailscale` load on demand (apps from the shared `services/AppLibrary.qml`, others from small bash one-liners). `menu.jsonc` is watched with `watchChanges: true`, so edits take effect without a restart; fork with `dhms plugin clone dhms.menu` for a user-owned copy under `~/.config/dhms/plugins/`. A clone still reads the in-tree `menu.jsonc`, because `defaultMenuPath` points there.

## Generated state

Provider rows and parsed menu items live in memory. `selectionFile`/`doneFile` payloads support dmenu-style callers; no persistent menu state file is shipped.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
