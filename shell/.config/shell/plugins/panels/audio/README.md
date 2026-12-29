# Audio panel

Volume, source/sink, and per-app mixer bar widget (`dhms.audio`, category Audio). `Panel.qml` doubles as the bar entry point and the expanded panel.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.audio`, kinds `["bar-widget"]`, entry `barWidget: Panel.qml`, category Audio |
| `Panel.qml` | output/input sliders, mute actions, sink/source pickers, playback streams, MPRIS matching, active-player highlight |
| `Model.js` | pure stream classification, sink availability parsing, device/stream labels, headphone glyphs, MPRIS label matching |

## Live config

Stowed to `~/.config/shell/plugins/panels/audio/`. First-party plugins are enabled unless `dhms.audio` is in `disabledPlugins[]`; place it in `bar.layout.<section>` of `~/.config/shell/shell.json` to show the bar chip. No dedicated settings form. Left-click opens the panel, right-click mutes or unmutes output and input together, and the wheel changes the output volume by 5%.

## Integration

Reads Pipewire nodes via `Quickshell.Services.Pipewire` and players via `Quickshell.Services.Mpris`; `dhms-audio-sink-availability` and `dhms-audio-output-sink` supply hardware presence and the physical sink behind a DSP sink. Volume and mute are set on the Pipewire nodes directly; `dhms-audio-output-set-default` and `dhms-audio-input-set-default` change the default device. The wheel shows its OSD with `shell.summon("dhms.osd", ...)`. `SUPER+CTRL+A` runs `dhms-shell shell toggle dhms.audio`; `dhms.media` supplies the active player when present.

## Generated state

None in this directory. Sink availability is polled every 5s while the panel is open; device and player lists live in memory; OSD state belongs to `dhms.osd`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
