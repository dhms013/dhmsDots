# tests

Automated tests for this repo. They exist so that an agent (or you) finds out
right after a change whether something broke on this
device, without installing anything or touching the running system.

`bin/dhms-test` runs them. It is plain Bash; there is no test framework.

## Quick start

No agent is needed for any of this:

```bash
dhms test                      # lint and test the changed code
dhms test --all                # everything: every file linted, every suite run
dhms test bin/screenshot       # one file and the suites that cover it
dhms test update migrations    # suites by name
dhms test --list               # suites, and which files each one covers
dhms test --all --no-live      # leave the running desktop out of it
dhms test --all --verbose      # print passed tests too
```

Documentation needs no tests: without arguments, Markdown files and files where
only plain comments changed are left out. Name a file, or use `--all`, to test it
anyway. The links in all READMEs are checked by the `repo` suite.

Exit status: `0` nothing failed, `1` something failed, `2` wrong usage.

## Reading the result

```text
Device: ThinkPad T14s Gen 1/20UHS0BX05
  built-in monitor:  eDP-1
  external monitors: 0
  ...
SKIP  monitors: external_monitors_are_on (no external monitor is connected)

FAIL  graphics: nvidia_variables_are_absent
      they point at a driver this device does not have
        unexpected: env  LIBVA_DRIVER_NAME
        ...
Results: 458 passed, 1 failed, 8 skipped (25s)
Log: /tmp/dhms/dhms-test-20261229-112425-600340.log
```

| Result | Meaning |
| --- | --- |
| `PASS` | Listed in the log, and on screen with `--verbose` |
| `FAIL` | Followed by what was expected and what happened |
| `SKIP` | Could not run here; the reason is in brackets. Not a pass |
| `No behaviour test covers these changed files` | Linted only. Consider adding a test |

Logs are in `/tmp/dhms/`, which is emptied at reboot; the last 10 are kept.
`/tmp/dhms/dhms-test-latest.log` links to the newest. Scratch files are removed
at the end of each run.

## Contents

```text
tests/
  suites/<name>.sh        the tests, one file per topic
  lib/lib.sh              assertions, the sandbox, access to the running desktop
  lib/device.sh           detects the hardware of this device
  lib/fake                stand-in for system commands (sudo, pacman, ...)
  lib/hl.lua              records what the Hyprland config sets
  lib/models.cjs          tests for the shell's JS models (needs node)
  lib/not-commands.txt    names that look like dhms commands but are not
  lib/run-one.sh          runs one test and stores its result
```

| Suite | Covers |
| --- | --- |
| `bash` | Interactive shell startup, `PATH`, `JAVA_HOME` |
| `battery` | Battery text, or silence on a device without one |
| `commands` | Screenshot, clipboard, notifications, speaker tuning |
| `device` | The hardware detection itself |
| `fan` | ThinkPad fan and its full-speed service, or motherboard fan |
| `graphics` | NVIDIA variables only with the NVIDIA driver; video decoding |
| `hypr` | Config validity, keybinds, theme colours |
| `installer` | A full `install.sh` run, and what happens when a step fails |
| `live` | Errors in the running Hyprland and shell, read-only |
| `migrations` | Run once, retry after failure, never prompt, `migrate-add` |
| `monitors` | Every connected monitor is on, placed correctly and shows the bar |
| `packages` | `pkg-update` keeps every package on its own source |
| `repo` | Called commands exist, doc links work, command metadata, suite headers |
| `runner` | `dhms test` itself: code is tested, documentation is not |
| `shell` | Plugin manifests, `dhms plugin validate`, JS models, menu ids, bar tooltips |
| `themes` | Every theme renders; bad names and URLs are refused |
| `update` | `dhms-update` with local changes, conflicts and failures |
| `vm` | Removing the Windows VM deletes its disk, but never without permission |
| `wiki` | The generated wiki pages list every keybinding and command |

## Rules for agents

1. Run `dhms test` after your last code edit, even if a hook already ran tests.
   Before reporting work that touches several areas, run `dhms test --all`.
2. Always report the result: how many passed, failed and were skipped, and the
   log path. For each failure give the test name, what was expected and what
   happened. Report this also when everything passed.
3. A failure does not stop you from finishing, but never hide it, and say
   whether your change caused it.
4. Fix the code, not the test. Change a test only when the behaviour it
   describes was meant to change, and say so.
5. When fixing a bug, first write a test that fails because of it.
6. A new command or feature comes with a test.
7. Run no tests when you only changed documentation or plain comments, and say
   that none were needed. Comments a tool reads (`dhms:`, `test:`, `shellcheck`,
   `qmllint`) count as code.
8. Say what was not tested: the skipped tests, and hardware this device lacks.

Claude Code (`.claude/hooks/test-edited.sh`) and OpenCode
(`.opencode/plugins/dhms-test.js`) run the matching tests after each code edit. Other
agents follow the rules above through [AGENTS.md](../AGENTS.md).

## Writing a test

A suite is a Bash file with two header lines and functions named `test_*`:

```bash
# shellcheck shell=bash
# test:summary=What this suite guarantees
# test:covers=bin/my-command packages/thing/*

test_refuses_a_typo() {
  sandbox
  ! run my-command --oops 2>/dev/null || fail "accepted a typo"
  assert_eq "$(calls)" "" "nothing ran"
}
```

`test:covers` holds space-separated globs, relative to the repo; `*` also
matches `/`. They decide which suites run for a changed file. The function line
must look exactly like `test_name() {`, because the runner finds tests by it.

Each test runs in its own process, in parallel with others, and has 120
seconds. The first failed assertion ends it.

| Helper | Use |
| --- | --- |
| `assert_eq <actual> <expected> <what>` | Equal text |
| `assert_contains` / `assert_lacks <text> <part> <what>` | Text has or lacks a part |
| `fail <text>`, `skip <reason>` | End the test |
| `sandbox` | Start a throwaway home; call it first |
| `run [NAME=value...] <command>` | Run a command inside the sandbox |
| `fake <name>...` | Replace commands with a stand-in that only logs the call |
| `fake_script <name> '<body>'` | Replace a command with your own script |
| `calls` | The logged calls, one per line |
| `needs <hardware>` | Skip unless this device has it; see below |
| `live`, `desktop <config> <package>` | Allow reading the real system or desktop; skipped with `--no-live` |
| `load_config` | What the Hyprland config sets on this device |
| `link_themes` | Link themes and templates as stow does |

`FAKE_FAIL='^paru -S'` makes matching calls fail. `FAKE_CHOICE` and
`FAKE_CONFIRM` answer `gum`. See the header of `lib/fake`.

## Safety

The sandbox (`bwrap`) has an empty home, no network, no session bus, and the
repo mounted read-only. `sudo`, `pacman`, `paru`, `systemctl` and `reboot` are
always stand-ins. Call `sandbox` before running any script that changes
something, and never run one of those directly from a test.

Tests that call `live` or `desktop` look at the real system. They must stay
read-only: never restart, reload, write or open anything.

## Devices

Tests look at the hardware, never at the host name or the git branch, so they
also work on a new device or someone else's. Each run detects again what is
there and prints it at the top of the report. A test about hardware the device
does not have is skipped, with the reason.

| `needs` | Runs only when |
| --- | --- |
| `internal-monitor` | A built-in monitor (`eDP`, `LVDS`, `DSI`) is connected |
| `external-monitor` | At least one other monitor is connected right now |
| `nvidia`, `no-nvidia` | The NVIDIA driver is, or is not, loaded |
| `battery`, `no-battery` | The device runs on a battery, or not |
| `thinkpad-fan`, `pwm-fan` | That kind of fan control is present |

What that means for monitors:

| Device | Tested |
| --- | --- |
| Laptop, nothing plugged in | The built-in monitor only |
| Laptop with external monitors | Built-in and every external monitor, and that they do not overlap |
| Desktop PC | Every external monitor, however many there are |

Monitors are counted at the start of each test, so plug one in and run
`dhms test monitors` to check it. No list of monitors needs updating.

A change made on one device is therefore **not** tested for the hardware of
another. After updating a device, run `dhms test --all` there once. Log out and
in first if graphics variables changed.

To cover a new kind of hardware, add its detection and a `needs` case to
`lib/device.sh`, and a test for that detection to `suites/device.sh`.

## Conventions

- Plain Bash, and `node` only for the shell's JS. No new dependency.
- Name a test after the behaviour, not the function it calls.
- Nothing personal in fixtures: this repo is public.
