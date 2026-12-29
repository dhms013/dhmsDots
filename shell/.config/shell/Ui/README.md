# Ui

Reusable QML component library exported as `qs.Ui` by `qmldir`. Every bar widget, panel, overlay, and menu composes these components rather than restyling surfaces locally.

## Contents

| Group | Components | Purpose |
|---|---|---|
| Bar | `BarWidget`, `BarIconButton`, `BarIndicator`, `WidgetButton` | bar chips, icon buttons, state indicators, and compact widget anchors |
| Surfaces | `BorderSurface`, `BorderOverlay`, `PopupCard`, `CursorSurface`, `PointerMoveGate`, `ScreenMoveRemap`, `Panel`, `PanelController`, `PanelKeyCatcher` | themed layer-shell surfaces, scrims, pointer/input routing, and panel open-state helpers |
| Panel parts | `PanelHero`, `PanelSectionHeader`, `PanelSeparator`, `PanelSlider`, `PanelActionButton`, `PanelToolTip`, `KeyboardPanel` | layout blocks inside expanded panels, and the keyboard-focusable popup window that holds them |
| Controls | `Button`, `ButtonGroup`, `ConfirmDialog`, `Dropdown`, `SearchableDropdown`, `MultiSelect`, `NumberField`, `TextField`, `Toggle`, `ToggleSwitch` | buttons, dialogs, selects, and editable fields with shared focus/keyboard behavior |
| Content helpers | `OpticalGlyph`, `SizedImage`, `SpeedTestOverlay` | font glyph sizing, bounded images, and the shared two-dial gauge cluster |

## Live config

Stowed to `~/.config/shell/Ui/`. Imported by module name as `qs.Ui`; there are no settings and no `shell.json` entry.

## Integration

Components read `Colors.*` and structural tokens from `qs.Commons` (`Colors`, `Style`, `Border`), so a theme change applies everywhere without reloading plugins. The dev gallery in `../plugins/dev-gallery/` renders the panel controls and form fields as a live smoke test; add a section there when adding a new common component.

## Generated state

None. All components are presentational or input-routing only; user state stays in plugins or user config.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
