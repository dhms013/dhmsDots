# browser extensions

Unpacked MV3 extensions loaded directly from `~/.dhmsDots/packages/browser/extensions` via the `--load-extension` flag in `../chromium-flags.tpl`. They are not copied into browser profiles; the browser reads these source files in place.

## Contents

| Directory | What it does |
|-----------|--------------|
| [copy-url/](copy-url/README.md) | Copies the active tab URL; native host writes the Wayland clipboard and toast |
| [yt-dlp/](yt-dlp/README.md) | Sends the page URL to a native host that runs yt-dlp |
| [whatsapp-slim/](whatsapp-slim/README.md) | Content script/CSS for WhatsApp Web theme and narrow-window avatar rail |

## Live config

`../../scripts/browsers.sh` substitutes `{{ EXTENSIONS_DIR }}` with `$DOTFILES_DIR/packages/browser/extensions` in six `~/.config/*-flags.conf` files, including `helium-browser-flags.conf`. Moving or renaming the repo invalidates every flag file until `browsers.sh` runs again.

## Integration

Each `manifest.json` has a fixed `key` so its derived extension id matches the `allowed_origins` in `../native-messaging-hosts/`. Host binaries live in `../../../bin/`; the two messaging extensions are inert without their host manifests in each profile.

## Generated state

Chromium caches service workers for `--load-extension`; `copy-url/background-4.js` is versioned in its filename to force re-registration after code changes.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
