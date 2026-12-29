---
name: dhms-dotfiles
description: Maintain and verify dhmsDots on Arch Linux. Use for Hyprland Lua, Quickshell plugins, bar CPU use, theme rendering and previews, package sources and updates, terminal copy/scroll/key problems, dhms commands, root services, ThinkPad fan and heat, and bootstrap migrations.
---

# Maintain dhmsDots

Read `AGENTS.md` at the repository root. Check the current branch and
worktree before editing. Before a live check, resolve the relevant
`~/.config` symlink to confirm which checkout the desktop is using.

Find the section for the directory you are changing. If it links a
reference, read that first; the details are only there.

## `shell/`: Quickshell bar, panels, plugins

[quickshell.md](references/quickshell.md): plugin manifests, CPU use, IPC
and restarts. [live-tests.md](references/live-tests.md): testing the bar,
menus and windows on the running desktop.

## `themes/`: templates, theme switcher, app theming

[theming.md](references/theming.md)

## `hypr/`: Hyprland Lua

Follow the imports in `hypr/.config/hypr/hyprland.lua` to the module that
owns the behavior. For monitor changes, check how `monitors.lua` uses the
connected `eDP-1` panel to select the laptop layout. Verify the affected
behavior in the active session when available.

For copy, paste, scroll or shortcut problems in a terminal app, including
those in `foot/`: [terminal-input.md](references/terminal-input.md).

## `bin/`: commands

Run `bin/dhms commands --check` for dispatcher changes.

For `pkg-update`, `dhms-update`, package sources and rebuilds:
[package-updates.md](references/package-updates.md).

For `dhms-fan`, an overheating laptop, or any systemd service that runs as
root: [thinkpad-fan.md](references/thinkpad-fan.md).

Write helpers and services in Bash, and use an existing `dhms-*` helper before
the tool it wraps. For power profiles, `dhms-powerprofiles-list --active-state`
reads and `dhms-powerprofiles-set` changes and saves the choice. If a system
command written in Python (such as `powerprofilesctl`) fails on a missing
module, retry with `PATH=/usr/bin:$PATH`: an agent's own virtualenv can hide the
system packages.

## `packages/`: bootstrap and migrations

Run `bin/dhms-test installer migrations`: it runs the real `install.sh` and
every migration in a sandbox. Never run them directly to test; the installer can change
packages and stowed configs and reboot the host.

## Before reporting

Run `bin/dhms-test` (no arguments: changed files; `--all`: everything). It
lints, then runs the matching suites in a sandbox, plus read-only checks of the
running desktop. The Claude Code hook and the OpenCode plugin run it after each
edit; other agents run it by hand. Always report passed, failed and skipped
counts, the log path and the details of each failure. How to read results and
write tests: `tests/README.md`.

Report the checks that passed and the desktop behavior you observed.
