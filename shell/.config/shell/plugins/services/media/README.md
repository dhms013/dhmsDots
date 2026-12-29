# Media service

MPRIS/Pipewire media service (`dhms.media`, kinds `service` + `bar-widget`) that centralizes player selection, playback control, and media OSD for the shell.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.media`, `keepLoaded: true`, service entry `Service.qml`, bar-widget entry `BarWidget.qml` |
| `Service.qml` | tracks `Mpris.players` and Pipewire playback streams, orders sources, selects the active player, handles actions/volume keys, owns IPC target `media` |
| `MediaModel.js` | pure proxy-player detection, metadata/label helpers, track signatures, and volume-step/OSD helpers |
| `BarWidget.qml` | now-playing chip: left-click plays or pauses, middle-click skips, right-click opens the popup with controls and source list, wheel goes to the previous or next track; finds the running service via `bar.shell.firstPartyServiceFor("dhms.media")` |

IPC methods include `status`, `playPause`, `next`, `previous`, `play`, `pause`, `sourceNext`, `sourcePrevious`, `sourceSwitch`, `sourceSwitchPrevious`, `volumeUp`, `volumeDown`, `toggleMute`, and `ping`.

## Live config

Stowed to `~/.config/shell/plugins/services/media/`. The service mounts at startup; the bar chip is enabled by placing `dhms.media` in `bar.layout.<section>` of `~/.config/shell/shell.json`. Disable the plugin with `disabledPlugins[]`.

## Integration

`dhms-shell media ...` forwards to IPC. The volume methods act only when the default sink is an `alsa_output.*` one and return `unhandled` otherwise; the volume keybindings in `hypr/.config/hypr/keybindings.lua` run `dhms-audio-output-volume` instead. Feedback goes through `shell.summon("dhms.osd", ...)`. `../../panels/audio/Panel.qml` reads `activePlayer` to highlight its stream in the mixer.

## Generated state

None owned here. Player lists, playback order, and track signatures are in memory; OSD state belongs to `dhms.osd`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
