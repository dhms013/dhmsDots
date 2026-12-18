---
name: dhms-dotfiles
description: Maintain and verify dhmsDots on Arch Linux. Use for Hyprland Lua, Quickshell plugins, theme rendering and previews, dhms commands, and bootstrap migrations.
---

# Maintain dhmsDots

Read `AGENTS.md` at the repository root. Check the current branch and
worktree before editing. Before a live check, resolve the relevant
`~/.config` symlink to confirm which checkout the desktop is using.

- **Hyprland:** Follow the imports in `hypr/.config/hypr/hyprland.lua`
  to the module that owns the behavior. For monitor changes, check how
  `monitors.lua` uses the connected `eDP-1` panel to select the laptop
  layout. Run `luac -p` on each changed Lua file and verify the affected
  behavior in the active session when available.
- **Quickshell:** Read `shell/.config/shell/README.md` and the relevant
  section of its `plugins/README.md`. Use `bin/dhms plugin validate <dir>`
  for third-party manifests. For built-in `dhms.*` plugins, check the
  manifest and entry points against `services/PluginRegistry.qml`.
  If a live check needs to recreate a `keepLoaded` service, use
  `bin/dhms restart quickshell` within the authorized task scope.
  Inspect the shell log and exercise the changed behavior.
- **Themes:** Edit templates under `themes/.config/themes/themed/` or
  theme sources under `themes/.config/themes/themeLists/`. Render a
  named theme into an existing scratch directory with
  `dhms-theme-render <theme-name> <output-dir>`. For preview changes,
  verify that selection applies the new theme and cancellation restores
  the committed theme in affected apps.
- **Commands and bootstrap:** Run `bin/dhms commands --check` for
  dispatcher changes.
  Test affected bootstrap steps in isolation. The full installer can
  change packages and stowed configs and reboot the host.

- **Lint before reporting:** Run `bin/dhms-lint` (no arguments lints
  every changed or untracked file; or pass paths). It runs `bash -n` and
  `shellcheck` on Bash, `luac -p` on Lua, Qt 6 `qmllint` on QML and `jq` on
  JSON, and exits 1 on any failure. Fix failures in files you touched. The
  Claude Code hook and the OpenCode plugin run it after each edit; other
  agents run it by hand. Lint proves syntax only, not desktop behavior.

Report the checks that passed and the desktop behavior you observed.
