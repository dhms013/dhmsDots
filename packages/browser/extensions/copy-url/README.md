# Copy URL extension

Manifest V3 extension that copies the active tab URL from the toolbar icon or `Alt+Shift+L`. Loaded unpacked via `--load-extension`; the clipboard write and confirmation toast belong to a native host, not the page.

## Contents

| File | Purpose |
|------|---------|
| `manifest.json` | MV3 manifest; `key` pins extension id `bgpiichlckmfanooecilcjemknkcpngb` and matches the host's `allowed_origins` |
| `background-4.js` | Service worker: command/click listener sends `{ url }` to native host `com.omarchy.copy_url` |
| `icon.png` | Toolbar icon at 16/48/128 px |

The versioned worker filename is deliberate: Chromium caches service workers for `--load-extension`, so a new URL forces registration of new code.

## Live config

`../../scripts/browsers.sh` renders `../../chromium-flags.tpl` into six `~/.config/*-flags.conf` files with `{{ EXTENSIONS_DIR }}` set to `packages/browser/extensions`. It also renders `../../native-messaging-hosts/com.omarchy.copy_url.json` into each profile's `NativeMessagingHosts/` with `__HOST_PATH__` set to `$DOTFILES_DIR/bin/browser-copy-url-host`.

## Integration

`../../../../bin/browser-copy-url-host` receives the URL over stdio and owns the Wayland clipboard plus toast. The other unpacked extensions are in `../whatsapp-slim/` and `../yt-dlp/`. Policy dirs are created as `root:wheel` 0775, so the user must be in `wheel` for later theme writes.

## Generated state

Host manifests in browser profiles are generated; nothing is stored here.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
