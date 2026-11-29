# Audio panel

Volume, source/sink, and per-app mixer bar widget (`dhms.audio`, category Audio). `Panel.qml` doubles as the bar entry point and the expanded panel.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.audio`, kinds `["bar-widget"]`, entry `barWidget: Panel.qml`, category Audio |
| `Panel.qml` | output/input sliders, mute actions, sink/source pickers, playback streams, MPRIS matching, media-service controls |
| `Model.js` | pure stream classification, sink availability parsing, device/stream labels, headphone glyphs, MPRIS label matching |

## Live config

Stowed to `~/.config/shell/plugins/panels/audio/`. First-party plugins are enabled unless `dhms.audio` is in `disabledPlugins[]`; place it in `bar.layout.<section>` of `~/.config/shell/shell.json` to show the bar chip. No dedicated settings form.

## Integration

Reads Pipewire nodes via `Quickshell.Services.Pipewire` and players via `Quickshell.Services.Mpris`; `dhms-audio-sink-availability` and `dhms-audio-output-sink` supply hardware presence/default-sink data, and `dhms-audio-*` helpers perform volume changes and OSD. The bar forwards toggle/forwarded IPC to `dhms-shell shell toggle dhms.audio`; `dhms.media` supplies the media-service state when present.

## Generated state

None in this directory. Sink/source availability and player lists are polled in memory; OSD state belongs to `dhms.osd`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
