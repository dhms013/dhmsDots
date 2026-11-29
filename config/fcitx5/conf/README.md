# fcitx5 addon config

`conf/` holds per-addon settings for fcitx5. Fcitx5 looks up files by addon name here, so `keyboard.conf` configures the keyboard addon and `mozc.conf` configures mozc.

## Contents

| File | Role |
|------|------|
| `keyboard.conf` | `EnableHintByDefault=False` plus empty `[Hint Trigger]` / `[One Time Hint Trigger]` sections: no completion hints and no global hint keys |
| `mozc.conf` | Only commented defaults (initial mode, candidate layout, preedit cursor, expand key) |
| `notifications.conf` | Only a commented `HiddenNotifications` default |
| `cached_layouts` | Large generated list of XKB layouts with their descriptions, languages, and labels |

## Live config

`config/fcitx5/conf/` → `~/.config/fcitx5/conf/` via [`dotfiles.sh`](../../../packages/scripts/dotfiles.sh); migration [`1791654517.sh`](../../../packages/migrations/1791654517.sh) copies the same tree with a backup step. See the [parent README](../README.md) for `config` and `profile`.

## Integration

The settings are read by the fcitx5 daemon launched from [`autostart.lua`](../../../hypr/.config/hypr/autostart.lua). The trigger keys that switch input methods are in the parent `config`, not here. `cached_layouts` feeds the layout picker in fcitx5's configuration UI.

## Generated state

`cached_layouts` is fcitx5-owned data, not a hand-maintained config: fcitx5 can rewrite it as layouts are enumerated, and this checkout is only a snapshot. Do not hand-edit it; change `keyboard.conf` or the parent files instead. `cp -R` overwrites all four files without backing them up.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
