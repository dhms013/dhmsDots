# Image picker

Fullscreen image-grid overlay (`dhms.image-picker`, kind `overlay`) used for wallpapers, themes, and any caller that needs to choose a file from directories of images.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.image-picker`, v1.1.0, kinds `["overlay"]`, `keepLoaded: true`, entry `ImagePicker.qml` |
| `ImagePicker.qml` | skewed carousel, filtering, live preview queue, selection/done-file round-trip, `image-selector` IPC target |
| `ImagePickerModel.js` | pure row parsing (`<path>\t<thumbnail>`), label building, filtering, index mapping |
| `list.sh` | lists images as TSV from newline-separated dirs; builds cached 1536x864 JPEG thumbnails in parallel under a lock |

## Live config

Stowed to `~/.config/shell/plugins/image-picker/`. First-party overlays need no `shell.json` entry; `keepLoaded` keeps the layer-shell window mounted. Directories default to the active theme's `backgrounds/` plus `~/Pictures/backgrounds`, overridable by `DHMS_IMAGE_SELECTOR_DIRS`/`_DIR`/`DHMS_STOCK_BACKGROUNDS_DIR`.

## Integration

Two drivers: `dhms-shell shell summon dhms.image-picker '<json>'` (payload `imageDirs`, `imageRows`, `selectedImage`, `selectionFile`, `doneFile`, `showLabels`, `filterable`) or `dhms-shell image-selector open ...` with positional, base64-encoded rows — the path `dhms-menu-images` uses. Preview mode `background` calls `dhms-shell background setInstant`; `theme` also calls `dhms-theme-live preview`. Theme scripts commit with `dhms-shell background setInstant`. `SUPER+CTRL+SPACE` opens it for backgrounds; `SUPER+CTRL+SHIFT+SPACE` opens the theme picker.

## Generated state

`~/.cache/dhms/image-selector/` holds `index.tsv` and thumbnails. Callers create `mktemp` selection/done files; the plugin writes the chosen path and touches `doneFile`, or clears it on cancel. Theme previews touch `~/.cache/dhms/nvim-live/neovim.lua`; committed state stays in `~/.config/themes/current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
