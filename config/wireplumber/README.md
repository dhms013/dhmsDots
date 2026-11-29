# WirePlumber

One ALSA tweak: use software mixing so hardware mixer quirks do not muffle audio on Realtek codecs.

## Contents

- `wireplumber.conf.d` — a **regular file** (not a directory) containing a `monitor.alsa.rules` fragment. It matches `device.name = "~alsa_card.*"` and sets `api.alsa.soft-mixer = true` for every ALSA card.

## Live config

`config/wireplumber/wireplumber.conf.d` → `~/.config/wireplumber/wireplumber.conf.d`, copied by [`dotfiles.sh`](../../packages/scripts/dotfiles.sh).

WirePlumber loads fragments from `~/.config/wireplumber/wireplumber.conf.d/*.conf`, i.e. from **inside a directory** whose name ends in `.d`, and only from files with a `.conf` suffix. The shipped path is a single file named exactly `wireplumber.conf.d`, so the rule is not on the standard load path; treat it as inert until it is placed in a `*.conf` fragment. Fixing that layout is a config change, not a docs change.

## Integration

[`services.sh`](../../packages/scripts/services.sh) enables `pipewire.service`, `pipewire-pulse`, and `wireplumber` for the user. [`dhms-audio-tuning`](../../bin/dhms-audio-tuning) removes an older fragment of its own at `~/.config/wireplumber/wireplumber.conf.d/90-dhms-speaker-tuning.conf`; that path is separate from this file.

## Generated state

None shipped. PipeWire/WirePlumber generate runtime state elsewhere (including `~/.local/state/wireplumber/`), never in this directory. `cp -R` overwrites the destination without backup.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
