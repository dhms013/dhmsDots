# browser provisioning

Sources used once at install time to wire Chromium-family browsers (Chromium, Chrome, Brave, Brave-Origin, Edge, Helium) for Wayland, keyring, theme color, and three unpacked extensions. `browsers.sh` renders these files into system and per-profile locations; browser binaries are not modified.

## Contents

| Path | Role |
|------|------|
| `chromium-flags.tpl` | Five flag lines; `{{ EXTENSIONS_DIR }}` is substituted with the absolute `packages/browser/extensions` path |
| [extensions/](extensions/README.md) | Copy URL, yt-dlp, WhatsApp Slim sources |
| [native-messaging-hosts/](native-messaging-hosts/README.md) | Two host manifests with a `__HOST_PATH__` placeholder |

## Live config

`../scripts/browsers.sh` (sudo) creates `/etc/chromium/policies/managed`, `/etc/opt/chrome/policies/managed`, `/etc/opt/edge/policies/managed` and `/etc/brave/policies/managed` as `root:wheel` 0775 — group-writable so `theme-browser` can write `color.json` without sudo, not world-writable. It renders `chromium-flags.tpl` into six `~/.config/*-flags.conf` files (Helium uses `helium-browser-flags.conf`), with `--ozone-platform=wayland`, `--password-store=gnome-libsecret`, and `--load-extension` pointing into this repo.

## Integration

`browsers.sh` calls `../../bin/theme-browser` at the end; `theme-set` calls it again on theme changes. `dhms-theme-live` writes Helium's `color.json` itself during a preview. Extension manifest `key` values pin the ids used in host `allowed_origins`. Requires the user in `wheel` and the repo to stay at `~/.dhmsDots`.

## Generated state

Two `NativeMessagingHosts/*.json` files in each of eleven profile roots, six flag files, and `color.json` policies are generated. Older installs may still have `a+rw` policy dirs; rerun `browsers.sh` on old machines to tighten them.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
