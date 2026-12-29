# native messaging hosts

Chrome native messaging manifests for the two unpacked extensions that need out-of-browser work. `browsers.sh` renders one copy of each into every supported Chromium-family profile.

## Contents

| File | Host |
|------|------|
| `com.omarchy.copy_url.json` | stdio host `../../../bin/browser-copy-url-host`; `allowed_origins` pins id `bgpiichlckmfanooecilcjemknkcpngb` |
| `com.omarchy.ytdlp.json` | stdio host `../../../bin/browser-ytdlp-host`; allowed id `dedjgknigfeelejglamclffonmophnfl` |

Both contain the literal `__HOST_PATH__`, replaced at install time with `$DOTFILES_DIR/bin/<host>`; these sources stay unchanged.

## Live config

`../../scripts/browsers.sh` writes `<profile>/NativeMessagingHosts/<name>.json` into eleven roots: Chromium, Chrome (stable/beta/unstable), Brave (Brave-Browser/Beta/Nightly/Brave-Origin), Edge (stable/dev), and Helium at `~/.config/net.imput.helium`. It also creates the four managed policy dirs as `root:wheel` 0775 and writes the flag files, then runs `bin/theme-browser`.

## Integration

Callers are `../extensions/copy-url/` and `../extensions/yt-dlp/`; each manifest `key` fixes the id in `allowed_origins`. Host scripts are Bash in `bin/` and report through `dhms-notification-send` (yt-dlp progress through `dhms-osd`); the browser cannot call them unless the rendered manifest exists in its profile.

## Generated state

Rendered JSON in profile dirs is disposable: rerun `browsers.sh` after moving the repo to repoint `path`. Nothing is stored here.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
