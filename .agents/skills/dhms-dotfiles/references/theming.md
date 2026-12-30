# Desktop theme pipelines

For work on a theme switcher that renders one palette into many app configs.

## 1. Trace the pipeline

Follow each entry point through pick, preview, commit and restore before
editing:

- Pick: `dhms-theme-switcher` -> `dhms-menu-images` -> `ImagePicker.qml`. The
  menu's themes list calls `theme-set` directly, without a preview.
- Preview: `dhms-theme-live preview <theme>` renders to scratch and recolors
  running apps. Cancel and Enter both restore the committed theme first.
- Commit: `theme-set` -> `theme-template` (render, validate, swap, push) ->
  `dhms-theme-live commit` -> `theme-gnome`, `theme-browser`,
  `hermes-theme-set`.

## 2. Change it

- Edit templates under `themes/.config/themes/themed/` or theme sources under
  `themes/.config/themes/themeLists/`.
- Read resolved values, such as `mode` in `current/theme/dhms-palette.json`,
  instead of re-deriving them. A second derivation drifts from the renderer.
- Where a consumer must parse raw colors, copy the renderer's fallbacks
  exactly. Preview sends resolved colors while commit and startup read raw
  ones, so a different fallback makes the committed theme differ from its
  preview. Match `Colors.loadColors` to `resolve_theme_colors`.
- Swap the active theme with `mv -T --exchange`, not delete then move, so a
  failure keeps the old theme. `-T` also handles an active path that is a
  symlink without touching the source behind it.
- When an app stays unthemed, check that its config selects the generated
  theme, not only that the file was published. Then check that every helper
  and package its hook gates on exists: hooks adapted from another distro can
  name missing ones and exit 0 silently.
- Replace only an app's default theme. Leave one the user picked.
- Colors passed through environment variables reach a program only when it starts.
  Hyprland, systemd, Herdr and open terminals each keep their own old copy, so
  a theme switch cannot update them. Read the theme file at call time instead, as
  `bin/gum` does for every gum call. To test it, run the command with the
  environment of an older process (`/proc/<pid>/environ`).
- Before promising live recoloring, find out how the app rereads its theme:
  file watcher, signal, IPC, or only at startup. Two interfaces of one app can
  differ. The Hermes TUI repaints when its skin file changes; the classic CLI
  reads the skin once at startup. Prefer a native watcher to patching the app's
  source, which its next update can overwrite. Ask before switching the user's
  interface to get it.
- Keep `selection_bg` in `hermes.yaml.tpl` unique within the rendered skin for
  every theme. `dhms-clipboard-copy-hermes` detects a selection by that color,
  and a clash can send Ctrl+C with nothing selected. Check all themes, because
  a mix does nothing when its two source colors are equal in one of them.
- Put comments in `hermes.yaml.tpl` at column 0. The validator in
  `hermes-theme-set` rejects indented ones and skips the whole skin.

## 3. Verify

1. Render and validate every theme, not only the active one
   (`dhms-theme-render <theme-name> <output-dir>` into an existing scratch
   directory, then `dhms-theme-live check <dir>`). Search for
   leftover `{{` with `grep -I`, because PNG files match by accident.
2. For a color-parsing change, compare its output with the resolved palette for
   all themes.
3. Test failure and light-mode paths in a temporary `HOME` with copied themes
   and stubs for desktop commands (`gsettings`, `hyprctl`, `dhms-shell`,
   `notify-send`, `pkg-present`) first on `PATH`. Unset `HERMES_HOME`. If all
   bundled themes are dark, make a light copy.
4. For preview changes, check that selecting applies the new theme and cancelling
   restores the committed one in the affected apps.
5. Live check: save the theme name and `readlink` of the wallpaper link,
   restart the shell if its QML changed, switch to a clearly different theme,
   inspect the apps, then switch back.
6. Restore the wallpaper too, because `theme-set` selects the first one
   alphabetically. Use `ln -nsf` with the saved target, then
   `dhms-shell background set <path>`. `background-set` stores the resolved
   path, which no longer matches the picker's rows.
7. For terminal apps, start a new session in tmux with `COLORTERM=truecolor`
   and compare the RGB codes from `tmux capture-pane -p -e` with the palette.
   Match `38;5;N` codes too, since apps may fall back to 256 colors in tmux.
   Use a private server (`tmux -L <name>`), so ending one probe can't break the
   next.
8. For a live-repaint check, keep one session open, replace only the app's theme
   file by rename, compare the codes before and after, then restore the file and
   confirm it with `cmp`.

## 4. Report

State separately what was seen live, what was only compared as values or tested
with stubs, and what stays uncovered: apps already open, preview, and hardcoded
art. Name any app setting changed outside the repo and how to undo it.
