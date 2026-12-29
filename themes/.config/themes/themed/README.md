# Theme templates

`themed/` is the render-template library for the theme engine. Each `*.tpl`
file is rendered with the palette from the active theme's `colors.toml` and
written into the generated `current/theme/` snapshot.

## Contents

| Template | Generated file | Consumer |
| --- | --- | --- |
| `btop.theme.tpl` | `btop.theme` | btop `current.theme` symlink |
| `chromium.theme.tpl` | `chromium.theme` | `theme-browser`, Helium policy |
| `dhms-palette.json.tpl` | `dhms-palette.json` | nvim live palette, shell preview |
| `foot.ini.tpl` | `foot.ini` | foot `include=` |
| `ghostty.conf.tpl` | `ghostty.conf` | Ghostty `config-file` |
| `gum_env.lua.tpl` | `gum_env.lua` | gum environment |
| `hermes.yaml.tpl` | `hermes.yaml` | Hermes |
| `hyprland-preview-share-picker.css.tpl` | `hyprland-preview-share-picker.css` | share picker |
| `hyprland.lua.tpl` | `hyprland.lua` | Hyprland `require("hyprland")` |
| `kitty.conf.tpl` | `kitty.conf` | Kitty `include` |
| `neovim.lua.tpl` | `neovim.lua` | nvim live theme |
| `shell.toml.tpl` | `shell.toml` | Quickshell `Colors.qml`, `applyTheme` |
| `starship.toml.tpl` | `starship.toml` | `~/.config/starship.toml` symlink |
| `vscode-theme.json.tpl` | `vscode-theme.json` | VS Code |
| `zen.css.tpl` | `zen.css` | Zen browser via `dhms-zen-theme` |

Tokens use the palette keys resolved by [`theme-template`](../../../../bin/theme-template):

```text
{{ background }}                       # hex, e.g. #1e1e2e
{{ background_strip }}                 # without the leading #
{{ background_rgb }}                   # r,g,b for decimal consumers
{{ mix background foreground 8% }}     # derived shade; also mix_strip, mix_rgb
{{ hypr_gradient accent background }}  # second key is the fallback
{{ shell_gradient accent background }}
{{ gradient_start accent }}
```

## Live config

`stow themes` installs these templates at `~/.config/themes/themed/`.
`theme-template` reads them from there (or `$DHMS_THEME_TEMPLATES_DIR`) and
writes the outputs to `~/.config/themes/current/theme/`. A themeList file with
the same output name wins: rendering is skipped when the destination already
exists, except `dhms-palette.json`, which is always regenerated as the live
data interface, and `zen.css`, which previews always render from the template.

## Integration

`theme-set <name>` calls `theme-template`, which copies the chosen theme source
into `next-theme/`, renders these templates there, and swaps it into
`current/theme`. `dhms-theme-render` uses the same templates for scratch-dir
previews. The consumer links and includes live in [themes root](../README.md);
no consumer reads a `.tpl` file directly.

## Generated state

Rendered outputs live only in the gitignored `current/theme/`. Edit these
templates or the theme sources in [../themeLists/](../themeLists/README.md);
never hand-edit generated files in `current/`, including `shell.toml` and
`neovim.lua`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
