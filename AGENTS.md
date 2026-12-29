# AGENTS.md

Personal Arch + Hyprland dotfiles/bootstrap installed at `~/.dhmsDots` (adapted from
Omarchy 4 "Quattro"). Not an app: there is no compile step — "installing" runs scripts that
stow configs into `~/.config`. Match existing shell/QML style; keep diffs minimal.

## Permissions & git
- **Inside this workspace (`~/.dhmsDots`): full permission to read, create, edit, delete, or
  move any file to accomplish the goal. Do not ask for confirmation — be direct.**
- **Outside the workspace: reading any file/folder is allowed. Do NOT modify (create, edit,
  delete) anything outside the workspace without the user's explicit confirmation or request.**
- **Git is read-only for agents.** Read commands are encouraged (`status`, `log`, `diff`,
  `show`, `branch`, `blame`, `ls-files`, …). Never run commands that write history or the
  remote — `add`, `commit`, `push`, `pull`, `merge`, `rebase`, `reset`, `checkout`, `stash`,
  `tag`, etc. — unless the user explicitly asks for that exact action in the current turn.

## Must-know gotchas
- **Per-machine branches.** `main` is shared by every machine; the others are for one machine
  (`thinkpad` = laptop, `asrock` = desktop PC) or one piece of work. This file is the same on all
  of them, so never assume which machine or branch you are on: run `git branch --show-current`
  and `hostnamectl` before editing. Changes for every machine belong on `main`, hardware-specific
  ones on the machine's branch. `dhms-update` stashes local changes, fast-forwards `main`,
  rebases, then restores.
- **Machine-local — never edit or commit:** `themes/.config/themes/current/` (runtime symlinks).
- `bin/` is on PATH (`bash/.config/bash/envs`, `config/uwsm/env`); `DHMSDOTS_PATH` = repo root.

## Commands live in `bin/`
- The `dhms` dispatcher (`bin/dhms`) discovers executable `bin/dhms-*` scripts and routes
  `dhms <group> <name>` → the file. Legacy plain names (`pkgadd`, `theme-set`) also route.
- Every command needs a metadata header comment: `# dhms:summary=` (required) plus optional
  `group`, `name`, `args`, `examples`, `alias`, `requires-sudo`, `hidden`. A new browsable
  group ⇒ add it to `GROUP_DESCRIPTIONS` in `bin/dhms`.
- Verify with `dhms commands --check` (route collisions / missing summaries); `--json` to inspect.

## Migrations
- One-shot per machine: `packages/migrations/<unix-ts>.sh`. Scaffold with `migrate-add`.
  `migrate-run` (run by `dhms update`) executes pending ones; done-state in
  `~/.local/state/dhms/migrations` (+ `/skipped`).
- End every `pkgadd` with `|| exit 1`, or a failed install still counts as done. A fresh install
  also runs migrations, through `packages/scripts/migrations.sh`.
- Usually omits a shebang, starts with `# shellcheck shell=bash`, exports
  `PATH="$HOME/.dhmsDots/bin:$PATH"`, and uses the timestamped `backup_if_exists` pattern.

## Quickshell (`shell/.config/shell`, stowed to `~/.config/shell`)
- One long-running instance, launched from `hypr/.config/hypr/autostart.lua`. Everything is a
  plugin: `plugins/<id>/manifest.json` with `schemaVersion: 1`, `kinds`, `entryPoints`;
  first-party ids use the reserved `dhms.*` namespace. Validate before landing:
  `dhms plugin validate <dir>` (mirrors `shell/services/PluginRegistry.qml`).
- Reload with `dhms restart quickshell` (sanctioned); `dhms-shell shell rescanPlugins` does
  not reliably recreate running `keepLoaded` services.
- IPC: `dhms-shell <target> <method> [args]`; `-q` = best-effort. No synchronous fs API
  (only async `FileView`/`Process`).
- Debug: `$XDG_RUNTIME_DIR/quickshell/by-id/<id>/log.qslog` (read with `strings`).
  Docs: `shell/.config/shell/README.md`, `plugins/README.md`.

## Hyprland = Lua
- `hypr/.config/hypr/hyprland.lua` requires `paths`, `autostart`, `envs`, `input`,
  `keybindings`, `looknfeel`, `monitors`, `windows` (+ optional theme override).
- Classic CLI dispatch does not work with the Lua config: use
  `hyprctl dispatch 'hl.dsp.focus({ workspace = "N" })'` or `hyprctl eval '<lua>'`.
  `.luarc.json` files load `/usr/share/hypr/stubs` and declare the `hl` global.

## Theming
- `theme-template` renders `themes/.config/themes/themed/*.tpl` →
  `~/.config/themes/current/theme/`. `dhms-theme-render <theme>` previews without committing
  the `current/background` symlink. Shell colors: `shell/.config/shell/Commons/Colors.qml`.

## Style & verification
- Shell: `#!/bin/bash` (not `env`), bash 5 `[[ ]]`/`(( ))`, 2-space indent, explanatory
  comments are the norm. Lint with `shellcheck` respecting `.shellcheckrc` (SC2155 disabled
  intentionally); sanity-check with `bash -n`.
- **Tests are mandatory for code changes.** After your last edit run `dhms test` (lint plus the tests matching the
  changed files); before reporting work across several areas run `dhms test --all`. Claude Code
  (`.claude/settings.json`) and OpenCode (`.opencode/plugins/dhms-test.js`) also run it after
  each edit; every other agent must run it itself.
- **No tests for documentation.** When you only changed Markdown files or plain comments, run no
  tests, and say that none were needed. Check the text against the code by reading instead.
  Comments a tool reads (`dhms:`, `test:`, `shellcheck`, `qmllint`) count as code.
- **Always report the test results**: passed, failed and skipped counts, the log path in
  `/tmp/dhms/`, and for each failure the test name, what was expected and what happened. Failures
  do not block finishing, but never leave them out.
- Fix a bug by first writing a test that fails; add a test with each new command. Guide:
  `tests/README.md`. `bin/dhms-lint` runs the linters alone. QML and monitor changes still need a
  live-shell check.
- Multiple machines: detect hardware at runtime, never by hostname or branch (`monitors.lua`
  detects `eDP-1`; `dhms-fan` auto-detects ThinkPad EC vs hwmon PWM). Tests do the same
  (`tests/lib/device.sh`) and skip what this device does not have, so report which device they ran
  on; hardware it lacks stays untested.

## Skills
- **Automatic, never wait to be asked:** before the final report of a task, check whether it taught
  something reusable about this repo or Arch Linux (a pitfall, a wrong assumption, a working test
  method). If so, add it to `.agents/skills/` in the same task and name it in the report.
- The same goes for a skill of your own that you create or update. If your skills are updated after
  you reply, carry the relevant parts over at the start of your next task here.
- Extend `.agents/skills/dhms-dotfiles/` first: details go in the matching `references/<topic>.md`,
  linked once from its directory's section in `SKILL.md`. Never cover a topic in two places. Create
  a separate skill only when the topic does not fit there.
- Write for any agent: leave out agent-specific tool names, personal data and session logs.
- If a skill's `description` changes, copy it to its pointer in `.claude/skills/<name>/SKILL.md`; a
  new skill needs a new pointer.

## Deeper references
- `.agents/skills/dhms-dotfiles/SKILL.md` (per-directory guides for this repo)
- `tests/README.md` (running and writing tests)
- `shell/.config/shell/README.md`, `shell/.config/shell/plugins/README.md`
