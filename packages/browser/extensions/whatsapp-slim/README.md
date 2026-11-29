# WhatsApp Slim extension

Manifest V3 content script that makes WhatsApp Web follow the system theme and collapse the chat list into an avatar rail in narrow windows. Loaded unpacked via `--load-extension`; no native messaging host.

## Contents

| File | Purpose |
|------|---------|
| `manifest.json` | MV3 manifest scoped to `https://web.whatsapp.com/*`, `run_at: document_start`; fixed `key` for a stable id |
| `system-theme.js` | Sets localStorage `system-theme-mode=true` once, then reloads the page |
| `whatsapp.css` | Media query at 1100 px: 90 px rail, hides search/tabs/banner, keeps unread badges over avatars, drops the app's min-width |

The CSS relies on stable structural ids (`#side`, `#main`, `#pane-side`) and `data-testid` hooks rather than WhatsApp's churning class names.

## Live config

`../../scripts/browsers.sh` renders `../../chromium-flags.tpl` into six `~/.config/*-flags.conf` files with `{{ EXTENSIONS_DIR }}` set to `packages/browser/extensions`. This extension has no host manifest.

## Integration

It is the third path in the flags template, alongside `../copy-url/` and `../yt-dlp/`. The browser applies CSS from this repo path at page load, so edits here take effect after a page reload.

## Generated state

None. The `system-theme-mode` flag is set inside the WhatsApp Web profile by the content script.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
