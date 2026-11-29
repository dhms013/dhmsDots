# Themes

The `themes` stow package is the source of `~/.config/themes`: palettes,
wallpaper sets, and templates that `theme-set` renders without editing sources.

## Contents

```
themes/.config/themes/           -> ~/.config/themes/
  themed/                        *.tpl render templates
  themeLists/<name>/             theme sources: colors.toml + static configs
  themeLists/<name>/backgrounds/ wallpaper sets
  current/                       generated, gitignored live snapshot
```

| Path | Role |
| --- | --- |
| [themed/](themed/README.md) | Color templates rendered into `current/theme/` |
| [themeLists/](themeLists/README.md) | Twelve selectable theme sources |
| `current/` | Live snapshot, symlinks, and the active theme name |

## Live config

`stow themes` maps this directory to `~/.config/themes/`. Only `themed/` and
`themeLists/` are tracked. `packages/scripts/theme.sh` creates `current/` and
points `current/theme` at the initial themeList; `theme-set` then replaces that
link with a snapshot built from the chosen themeList (static files copied,
missing files rendered from templates).

| Consumer | Live path fed by `current/` |
| --- | --- |
| btop | `~/.config/btop/themes/current.theme` -> `current/theme/btop.theme` |
| foot | `~/.config/foot/foot.ini` includes `current/theme/foot.ini` |
| ghostty | `~/.config/ghostty/config` sets `config-file` to `current/theme/ghostty.conf` |
| kitty | `~/.config/kitty/kitty.conf` includes `current/theme/kitty.conf` |
| hypr | `hyprland.lua` loads `current/theme/hyprland.lua`; colors are applied over IPC |
| nvim | `lua/plugins/theme.lua` -> `~/.cache/dhms/nvim-live/neovim.lua`, copied from `current/theme/neovim.lua` |
| shell | `Commons/Colors.qml` reads `current/theme/colors.toml` and `shell.toml`; `applyTheme` swaps them live |
| starship | `~/.config/starship.toml` -> `current/theme/starship.toml` |
| browser | `theme-browser` reads `current/theme/chromium.theme`; `zen.css` is published for Zen |
| wallpaper | `current/background` -> a file in `current/theme/backgrounds/` |

## Integration

| Script | Role |
| --- | --- |
| [`theme-set`](../../../bin/theme-set) | Normalizes the name, renders, reloads btop/Hyprland, commits live colors, updates browser and GTK |
| [`theme-template`](../../../bin/theme-template) | Copies static files, renders `themed/*.tpl`, swaps `next-theme` into `current/theme`, sets the wallpaper, pushes shell/nvim/browser |
| [`dhms-theme-render`](../../../bin/dhms-theme-render) | Renders a theme into a scratch directory for picker previews without committing |
| [`dhms-theme-switcher`](../../../bin/dhms-theme-switcher) | Builds the picker grid from `themeLists/*/preview.png` (or the first wallpaper) |
| [`theme-install`](../../../bin/theme-install) | Clones a theme repo into `themeLists/` and applies it |

`applyTheme` details: [shell docs](../../../shell/.config/shell/README.md).

## Generated state

`themes/.config/themes/current/` is gitignored. `current/theme` starts as a
symlink to a themeList and becomes a generated directory after `theme-set`;
`theme.name`, `background`, and `next-theme` are also generated. Picker
previews are cached under `~/.cache/dhms/theme-selector/`, not in the repo.
The committed `preview.png` files in `themeLists/` are sources.

Edit `.tpl` files in [themed/](themed/README.md) or the theme sources in
[themeLists/](themeLists/README.md). Never hand-edit `current/`, the `theme`
link, or cached previews.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
