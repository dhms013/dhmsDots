# Shell service plugins

First-party service-kind plugins that run quietly in the shell rather than in the bar or panels. This directory is plugin content; the host's registry code lives in `../../services/`.

## Contents

| Directory | id | Role |
|---|---|---|
| `battery/` | `dhms.battery` | UPower battery watcher, low-battery warning, AC/battery profile switching |
| `media/` | `dhms.media` | MPRIS/Pipewire media state, player selection, source cycling, volume/OSD actions, and a bar widget |

## Live config

Stowed to `~/.config/shell/plugins/services/`. These are first-party services: they mount at startup unless their id is in `disabledPlugins[]`. `dhms.media` also has a `bar-widget` kind, so its chip is placed via `bar.layout.<section>` in `~/.config/shell/shell.json`. `dhms.battery` has no bar entry.

## Integration

`shell.qml` instantiates service entry points and exposes them to other plugins through `firstPartyServiceFor(id)` — the DND indicator uses that for `dhms.notifications` and the media bar widget for `dhms.media`. Service IPC targets are `media`; battery has no IPC target. Battery uses `bin/` helpers for notifications and power profiles; media shows its OSD with `shell.summon("dhms.osd", ...)`.

## Generated state

`dhms.battery` keeps a `notifiedLowBattery` flag via `PersistentProperties { reloadableId: "dhms-battery" }`; media state is live MPRIS/Pipewire data. Neither owns files in the stow tree.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
