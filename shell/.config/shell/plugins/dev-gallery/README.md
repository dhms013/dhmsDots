# Dev gallery

Developer reference panel (`dhms.dev-gallery`, kind `panel`) that renders the common `qs.Ui` controls as a live playground and smoke test.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.dev-gallery`, kinds `["panel"]`, entry `GalleryPanel.qml`; description includes the summon command |
| `GalleryPanel.qml` | long in-tree gallery: sections for cursor surface, buttons, tooltip, slider, text and number fields, toggles, dropdowns, and a composed example; keyboard/pointer cursor; optional `{"section":"..."}` payload to open focused on one of them |

The file deliberately uses only imported common components, never inline reimplementations; add a section when adding a new common component.

## Live config

Stowed to `~/.config/shell/plugins/dev-gallery/`. Panels load on summon (`dhms-shell shell summon dhms.dev-gallery '{}'`), not at startup; no `shell.json` entry is required. Disabled first-party panels are recorded in `disabledPlugins[]`.

## Integration

`dhms-shell shell summon dhms.dev-gallery '{"section":"dropdown"}'` opens it on one section; the names are in `visibleSections` in `GalleryPanel.qml`. Colors and geometry come from `qs.Commons` `Colors`/`Style`, so the gallery reflects the current theme and Hyprland corner/gap values. `qs.Ui` is the same module the bar widgets and panel plugins import.

## Generated state

None. The panel is read-only with respect to user config.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
