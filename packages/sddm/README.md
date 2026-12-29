# SDDM theme

Install source for the login screen. `sddm.sh` copies it to the system theme directory and sets it active; nothing here is stowed.

## Contents

`dhms/` — see [dhms/README.md](dhms/README.md): `Main.qml`, background `1.png`, `logo.png`.

## Live config

`../scripts/sddm.sh` runs only if `command -v sddm` succeeds. It does `sudo cp -r packages/sddm/dhms /usr/share/sddm/themes/` and writes `/etc/sddm.conf` with `[Theme] Current=dhms`. An existing `/etc/sddm.conf` is copied to `/etc/sddm.conf.bak.<timestamp>` first; the file is then replaced, not merged, so unrelated sections are dropped.

## Integration

Runs after `theme.sh` in the `../../install.sh` module order and can be run on its own with `bash packages/scripts/sddm.sh`. The theme is self-contained QML using stock QtQuick modules and SDDM's `sddm.login` API; no shell or `bin/` dependency at login time.

## Generated state

`/usr/share/sddm/themes/dhms/` and `/etc/sddm.conf` are generated system state.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
