# Image picker

Fullscreen image carousel overlay (`dhms.image-picker`, kind `overlay`) used for wallpapers, themes, and any caller that needs to choose a file from directories of images.

## Contents

| File | Role |
|---|---|
| `manifest.json` | id `dhms.image-picker`, v1.1.0, kinds `["overlay"]`, `keepLoaded: true`, entry `ImagePicker.qml` |
| `ImagePicker.qml` | skewed carousel, filtering, live preview queue, selection/done-file round-trip; `shell.qml` owns the `image-selector` IPC target (`open`, `preload`, `cancel`, `apply`, `ping`) and forwards to it |
| `ImagePickerModel.js` | pure row parsing (`<path>\t<thumbnail>`), label building, filtering, index mapping |
| `list.sh` | lists images as TSV from newline-separated dirs; builds cached 1536x864 JPEG thumbnails in parallel under a lock |

## Live config

Stowed to `~/.config/shell/plugins/image-picker/`. First-party overlays need no `shell.json` entry; `keepLoaded` loads it at startup and keeps it mounted. Directories default to the active theme's `backgrounds/` plus `~/Pictures/backgrounds`, overridable by `DHMS_IMAGE_SELECTOR_DIRS`/`_DIR`/`DHMS_STOCK_BACKGROUNDS_DIR`.

## Integration

Two drivers: `dhms-shell shell summon dhms.image-picker '<json>'` (payload `imageDirs`, `imageRows`, `selectedImage`, `selectionFile`, `doneFile`, `showLabels`, `filterable`, `previewMode`) or `dhms-shell image-selector open ...` with the same values as positional arguments and base64-encoded rows — the path `dhms-menu-images` uses. Preview mode `background` (the default) calls `dhms-shell background setInstant`; `theme` calls `dhms-theme-live preview <theme>`; `none` disables previews. Without a `selectionFile`, the choice is applied directly: the `current/background` symlink is repointed and `background setInstant` is called. `SUPER+CTRL+SPACE` opens it for backgrounds; `SUPER+CTRL+SHIFT+SPACE` runs `dhms-theme-switcher`, which opens it in `theme` mode.

## Generated state

`~/.cache/dhms/image-selector/` holds `index.tsv`, thumbnails, and the row caches of `dhms-menu-images`. Callers pass a selection file and a `doneFile` path that does not exist yet; the plugin writes the chosen path and touches `doneFile`, and on cancel only touches `doneFile`. At startup it copies the theme's `neovim.lua` to `~/.cache/dhms/nvim-live/neovim.lua` if that file is missing; theme previews write `preview.json` next to it; committed state stays in `~/.config/themes/current/`.

## Conventions

- Match the house writing style used in `shell/.config/shell/README.md`: same heading order, tables, code fences, relative links, terse plain language.
- No new stack: reuse existing Bash scripts and `dhms-*` helpers in `bin/`; do not introduce another language, runtime, or dependency there (or elsewhere in the repo) without explicit permission. See `AGENTS.md` and `bin/dhms commands --check`.
