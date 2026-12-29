# Commons

Shared QML singletons imported as `qs.Commons` by the shell host and every plugin. Pure helpers, palette, and structural style tokens; no per-plugin state lives here.

## Contents

| File | Role |
|---|---|
| `qmldir` | declares module `qs.Commons` with singletons `Border`, `Colors`, `Style`, `Util` |
| `Colors.qml` | palette from `theme/colors.toml` plus per-surface roles from `theme/shell.toml`; watched user override at `~/.config/dhms/shell.toml` |
| `Style.qml` | corner rounding, half the outer gap, and reduced motion read from Hyprland, state tokens, spacing/font scale, bar dimensions |
| `Border.qml` | border-spec factory (`flat`, `none`, `surfaceSpec`) used by `qs.Ui` surfaces |
| `BorderGeometry.js` | `.pragma library` helpers for width specs, alpha, color normalization, gradients, and border paths behind `Border` and `qs.Ui.BorderOverlay` |
| `Util.qml` | stateless helpers: `shellQuote`, `fileUrl`, `decodeBase64`, wheel steps, module JSON parsing, layout normalization |

## Live config

Stowed to `~/.config/shell/Commons/`; imported by module name, never edited for per-machine tuning. Values come from `~/.config/themes/current/theme/colors.toml`, `.../shell.toml`, and `~/.config/dhms/shell.toml`. No `shell.json` entry.

## Integration

`shell.qml` implements the `shell applyTheme` IPC by calling `Colors.loadColors`, `Colors.loadShell`, and `Style.scheduleRefresh()`. Bars, panels, overlays, and menus bind directly to these singletons so a theme swap repaints them without a restart. `shell previewTheme` and `shell clearThemePreview` do the same for a temporary preview. `Style` re-reads `hyprctl getoption decoration:rounding`, `general:gaps_out`, and `animations:enabled` at startup, after theme application, and when Hyprland reloads its config.

## Generated state

None. Reloads are driven by watched files, Hyprland events, or theme IPC. The theme's own `colors.toml` and `shell.toml` are read once at startup, not watched.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
