# yt-dlp extension

Manifest V3 extension that hands the current page URL to a native host running yt-dlp. Loaded unpacked via `--load-extension`; downloads and desktop notifications are owned by the host.

## Contents

| File | Purpose |
|------|---------|
| `manifest.json` | MV3 manifest; `key` pins extension id `dedjgknigfeelejglamclffonmophnfl`, with `activeTab`, `scripting`, `nativeMessaging` permissions |
| `background.js` | Sends `http(s)` URLs to `com.omarchy.ytdlp` on `Alt+Shift+D` or toolbar click; falls back to `location.href` via `scripting` |
| `icon.png` | Toolbar icon at 16/48/128 px |
| `download-video.svg` | Download-arrow artwork shipped with the source |

## Live config

`../../scripts/browsers.sh` renders `../../chromium-flags.tpl` into six `~/.config/*-flags.conf` files with `{{ EXTENSIONS_DIR }}` set to `packages/browser/extensions`. It renders `../../native-messaging-hosts/com.omarchy.ytdlp.json` into eleven profile roots' `NativeMessagingHosts/` with `__HOST_PATH__` set to `$DOTFILES_DIR/bin/browser-ytdlp-host`.

## Integration

The extension only forwards a URL; `../../../../bin/browser-ytdlp-host` runs yt-dlp and reports progress. Its manifest `key` matches the host `allowed_origins`. Browser policy dirs are `root:wheel` 0775, so the user needs `wheel` membership for theme writes.

## Generated state

Rendered host manifests are disposable; no runtime state is written here.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
