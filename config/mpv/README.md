# mpv

Player keys plus a vendored script that turns the current directory into a playlist. mpv is the MIME default for video and is also launched from download notifications.

## Contents

| Path | Role |
|------|------|
| `input.conf` | `h`/`l` seek -5/+5 seconds, `k`/`j` adjust volume by +2/-2, `q` quits; no other remaps |
| [`scripts/autoload.lua`](scripts/README.md) | Vendored upstream script that prepends/appends alphabetically sorted media files from the current directory |

## Live config

```
config/mpv/input.conf          -> ~/.config/mpv/input.conf
config/mpv/scripts/autoload.lua -> ~/.config/mpv/scripts/autoload.lua
```

Both come from [`dotfiles.sh`](../../packages/scripts/dotfiles.sh), with no backup and no pruning of extra files in `~/.config/mpv`.

## Integration

- [`defaults.sh`](../../packages/scripts/defaults.sh) registers `mpv.desktop` for video MIME types and `application/ogg`.
- [`windows.lua`](../../hypr/.config/hypr/windows.lua) matches class `^(mpv)$`: floating, centered, full opacity.
- [`browser-ytdlp-host`](../../bin/browser-ytdlp-host) puts `mpv -- <quoted path>` in the "Download complete" toast, so `input.conf` applies to downloads opened from a notification.
- mpv is in [`pkgList`](../../packages/pkgList).

## Generated state

`autoload.lua` keeps its playlist state only for the current process. mpv's own runtime files (`watch_later/`, caches) are not shipped here. The script documents optional `~/.config/mpv/script-opts/autoload.conf`, which this repo does not ship — creating one there is the supported way to tune it.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
