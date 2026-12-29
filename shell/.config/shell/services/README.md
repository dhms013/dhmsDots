# Shell engine services

Shared engine components injected into the running `dhms-shell` host. These are not plugins: nothing here has a `manifest.json` or a `shell.json` entry.

## Contents

| File | Role |
|---|---|
| `PluginRegistry.qml` | scans first-party `../plugins/` and user `~/.config/dhms/plugins/`, validates manifests, merges enabled/disabled state, and owns bar placement helpers |
| `BarWidgetRegistry.qml` | registry of loaded bar widget components and their metadata (`widgets`, `revision`, `changed`, `register`, `unregister`, `metadataFor`, `availableIds`, `has`) |
| `AppLibrary.qml` | shared desktop-entry list, icon index, hidden-entry filtering, launching through `uwsm-app -- gtk-launch`, and launch feedback through `dhms-shell osd` |
| `AppSearch.js` | pure entry name/subtext, keyword text, acronym, fuzzy-score, and sort helpers |
| `hidden-entries.sh` | lists desktop files hidden by `Hidden`, `NoDisplay`, `OnlyShowIn`, and `NotShowIn` for the app library |

## Live config

Stowed to `~/.config/shell/services/`. `shell.qml` sets `PluginRegistry.firstPartyDir`, `shellConfigProvider`, and `shellConfigMutator`; the registry reads/writes the canonical `~/.config/shell/shell.json` and watches `~/.config/dhms/plugins/`. Registries are instances, not singletons: `shell.qml` creates one of each and injects it into plugins, because relative-path imports do not share singleton state.

## Integration

The registry rejects third-party ids in the `dhms.*` namespace, ids already used by a built-in, and unsafe entry-point paths; first-party services load at startup and `dhms.bar` stays the default bar until another bar is enabled. `firstPartyServiceFor(id)` is how widgets reach running services; `dhms-shell shell listPlugins`, `enablePlugin`, `setPluginEnabled`, `rescanPlugins`, `putBarWidget`, `moveBarWidget`, and `setBarWidget` drive the same registry. `AppLibrary.qml` reads `../config/launcher.hides` for extra hidden ids, and `dhms-shell app-library hide <id>` adds one.

## Generated state

`~/.config/dhms/plugins/` is created at shell startup for cloned/user plugins; manifests and selected files under it are user-owned. Registry caches and widget maps are in memory.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
