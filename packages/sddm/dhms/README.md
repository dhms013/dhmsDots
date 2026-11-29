# dhms SDDM theme

Self-contained QML login screen installed to `/usr/share/sddm/themes/dhms` by `../../scripts/sddm.sh`.

## Contents

| File | Role |
|------|------|
| `Main.qml` | Black fullscreen root, stretched `1.png` background, centred `logo.png` and password field; calls `sddm.login(userModel.lastUser, text, sessionModel.lastIndex)` |
| `1.png` | Background image (~2 MB), loaded relative to the installed theme directory |
| `logo.png` | Centred logo (~390 KB) |

## Live config

`../../scripts/sddm.sh` copies this whole directory with `sudo cp -r`; the QML resolves `1.png` and `logo.png` relative to its installed location. `/etc/sddm.conf` is backed up timestamped, then rewritten with `[Theme] Current=dhms`. The step is skipped when `sddm` is not installed.

## Integration

No `bin/` or stow integration: SDDM loads the QML directly at login. Browser theme changes from `bin/theme-browser` do not affect this screen.

## Generated state

Installed copies under `/usr/share/sddm/themes/dhms/` are disposable; edit sources here and rerun `sddm.sh`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
