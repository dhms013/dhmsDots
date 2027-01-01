---
name: dhms-dotfiles
description: Maintain and verify dhmsDots on Arch Linux. Use for Hyprland Lua, Quickshell plugins, bar CPU use, theme rendering and previews, package sources and updates, terminal copy/scroll/key problems, dhms commands, root services, ThinkPad and desktop fan control, the installer and migrations, tests, agent edit hooks, and READMEs.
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

The GitHub wiki is a separate git repo, not part of this checkout. After a
change to a keybinding or a `dhms:` header, tell the user its Keybindings and
Commands pages need `dhms wiki generate <wiki-dir>`; the other pages are written
by hand and hold only what was really tested or is in use. Ask before cloning the
wiki, and before every push: earlier permission does not carry over.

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

- Reject unknown arguments before doing any work, so a typo cannot start the
  default action.
- A command that deletes data names in its prompt what goes and what stays. Stop
  before deleting if an earlier step was refused or failed, and unlink a symlink
  instead of following it. Test accept, cancel, refused and linked.
- A script that switches branches keeps running the version it started with, but
  the commands it calls come from whatever is checked out at that moment.
- Avoid `ls` in files an interactive shell sources: it is an alias here.

## `packages/`: installer and migrations

[migrations.md](references/migrations.md). Never run `install.sh` or `migrate-run`
to test: they change packages and configs, and the installer reboots the host.

## `tests/`, `.claude/`, `.opencode/`

How to run and write tests: `tests/README.md`. Show that a new test fails on the
old code before trusting it. Detect hardware, never the branch or host name.

For the hooks that test each edit: [edit-hooks.md](references/edit-hooks.md).

## READMEs

When a change alters what a folder's README describes, correct it in the same
task. Check claims by reading the code: file lists against `git ls-files`, ids,
defaults, key binds, and which script calls what. Describe the current state
only, and leave READMEs by theme or plugin authors alone.

## Before reporting

After a code change, run `bin/dhms-test` (no arguments: changed files; `--all`: everything). It
lints, then runs the matching suites in a sandbox, plus read-only checks of the
running desktop. The Claude Code hook and the OpenCode plugin run it after each
edit; other agents run it by hand. Always report passed, failed and skipped
counts, the log path and the details of each failure. When only Markdown or plain comments changed,
run no tests.

If the task taught something reusable, add it to this skill now, as the Skills
section of `AGENTS.md` says.

Report the checks that passed and the desktop behavior you observed.
