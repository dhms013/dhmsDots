# mpv autoload script

`autoload.lua` is a vendored copy of mpv's directory-playlist script. It runs on `start-file` and adds media files from the played file's directory around the current entry.

## Contents

- `autoload.lua` — upstream script with its option documentation in the header comment. Defaults: images, video, and audio enabled; hidden files ignored; `directory_mode=auto` (lazy for directories); `same_type=false`; at most 5000 files per side and 20 directory levels. It stops on manual playlists and on duplicates.

## Live config

`config/mpv/scripts/autoload.lua` → `~/.config/mpv/scripts/autoload.lua`, copied by [`dotfiles.sh`](../../../packages/scripts/dotfiles.sh). See the [mpv README](../README.md) for `input.conf`.

## Integration

mpv loads every Lua file under `~/.config/mpv/scripts/` automatically; no config line enables it. Options are read from `~/.config/mpv/script-opts/autoload.conf` (for example `ignore_patterns=^~,^bak-,%.bak$`) or from mpv script-opts flags. [`browser-ytdlp-host`](../../../bin/browser-ytdlp-host) launches mpv for downloaded media, so downloads pick up autoload too.

## Generated state

None on disk. The scanned list, insertion positions, and `added_entries` set live in the mpv process and disappear when it exits. This is third-party code: prefer a `script-opts` file over editing the script, since `cp -R` overwrites local edits on reinstall.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
