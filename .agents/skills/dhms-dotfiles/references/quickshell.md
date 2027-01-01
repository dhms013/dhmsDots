# Desktop shell and bar work

For Quickshell/QML bars, panels, indicators and the scripts behind them.
Covers measuring, changing and live-testing.

## 1. Find the owner

- Read `shell/.config/shell/README.md` and the relevant section of its
  `plugins/README.md`.
- Validate third-party manifests with `bin/dhms plugin validate <dir>`. For
  built-in `dhms.*` plugins, check the manifest and entry points against
  `services/PluginRegistry.qml`.

## 2. Measure

1. Run `python3 scripts/shell-cpu.py 60` from the skill's directory. Judge
   own CPU **plus** reaped-child CPU: `ps` shows only the shell itself, while
   spawned pollers can cost many times more.
2. Note the monitor count and active indicators. Widgets exist once per
   monitor, so spawn counts multiply.
3. Compare spawn counts as well as CPU time. Other load inflates CPU time
   but not the counts.
4. Cost a command with `resource.getrusage(RUSAGE_CHILDREN)` over ~20 runs
   and multiply by runs per minute to rank the pollers.

Fix polling before considering a daemon or a rewrite: a new UI language does
not remove the cost of spawned commands.

## 3. Change

- **State changed by our own scripts:** have the script tell the shell over
  IPC (`dhms-shell -q dhms.indicators refresh`) and keep a 10-15 s poll as a
  fallback for crashes. If a process starts or exits late, wait for the new
  state before the refresh, or the indicator reads the old one.
- **`/proc` and small files:** use `FileView` with `reload()` on a timer, not
  a script. `/proc` raises no change events.
- **Status that depends on fetched data:** confirm something refreshes that
  data. An indicator reading a stale cache looks the same as "nothing new".
  For update icons, see [package-updates.md](package-updates.md).
- **Network or slow checks:** run one per shell (the `ipcOwner` copy) and hand
  the result to the other monitors' copies. Keep the check pending until it
  succeeds: wait on `Networking.connectivity` while offline, retry every 30 s
  if it fails online, and keep the last state meanwhile. End the script's
  output with a status line so a failed check cannot read as "nothing found".
- **Boot-time connectivity:** NetworkManager can report `Limited` on its first
  boot-time check because it races DHCP, and keep that state until something
  calls `Networking.checkConnectivity()`. In `panels/network`, re-check while
  the settle window is still open (`limitedRecheck`) and only show the limited
  icon once it survives; on a disconnected machine with a wired device show
  the cable-off glyph, not Wi-Fi-off.
- **After unlock:** watch `locked` on
  `bar.shell.firstPartyServiceFor("dhms.lock")`.
- **A window that opens another and closes:** launch the second with
  `hyprctl dispatch 'hl.dsp.exec_cmd("...")'`. A child of the closing terminal
  shares its systemd scope and dies with it, even under `setsid -f`.
- **Hyprland dispatch:** use the Lua form, such as
  `hl.dsp.focus({ window = "address:<addr>" })`. The classic form is rejected, and
  code that discards the output then fails silently. When fixing one, search `bin/`
  and `shell/` for others.
- **Actions that fail without an error:** the menu opens its first page for an id
  missing from `menu.jsonc`, and `bar.showTooltip(target, ...)` shows nothing unless
  the target has a `tooltipHovered` property that is true while hovered. The `shell`
  test suite checks both.
- **Settings with a saved choice:** call the helper that remembers it
  (`dhms-powerprofiles-set autodetect <profile>`), not the tool it wraps, or the
  next automatic change undoes the choice.
- **Commands behind the UI:** add a mode to the command that owns the feature, as a
  plain-word subcommand like `dhms-update log`. Test the exact command line the icon
  or menu runs, because an added argument can break quoting in a wrapper.
- **Process checks:** run `pgrep --quiet` directly and read the exit code in
  `onExited`; a `bash -c` wrapper adds cost.
- **Hidden layouts:** `visible: false` does not stop timers or processes.
  Give the unused layout an empty model or an inactive `Loader`.
- **`DesktopEntries.applications` changes** also fire when the list is
  identical. Debounce and compare sorted ids before scanning.
- **Optional packages:** check for one only in the action that turns the
  feature on, and install it there (`pkgadd`), enabling its service if the
  package ships it disabled. Keep polled `status` commands free of package
  checks; `pacman -Q` can cost more than the status query.
- A stowed config links into the checkout, so saved edits reach the live
  desktop. Finish related edits in one go.
- `bin/dhms-lint` runs qmllint with `-I /usr/lib/qt6/qml` (Quickshell modules)
  plus a temp import root where `qs` points at the shell tree; without the
  latter some files (network `Panel.qml`) make qmllint spin at 100% CPU until
  the timeout. Do not chase that by renaming or restructuring the file.
- The QML run must stay warning-free: `--max-warnings=0`, with
  `.qmllint.ini` in the repo root disabling the checks Quickshell QML cannot
  satisfy (unqualified scope-chain access, missing-property on dynamic
  objects, qmllint bugs: qmldir `import` lines like Quickshell.Hyprland,
  engine-only PanelWindow, some typeinfo exports). New warnings therefore
  fail `dhms test`. One-construct suppressions use
  `// qmllint disable <tag>` / `enable` pairs with the bracket tag name
  (`syntax`, `property-override`, ...); a comment that merely starts with
  "qmllint" is parsed as a directive and errors.
- `pragma ComponentBehavior: Bound` is file-wide and goes at the very top of
  the file, before imports — inside a component body it is a syntax error.
  It binds every inner component in the file, so delegates then lose model
  context (`modelData`/`index` need `required property` instead). Only add
  it to files whose delegates already use required properties.
- When converting `var` to `let`/`const` in loops: a C-style `for` counter
  is reassigned by the increment clause, so it must be `let`, never `const`
  (runtime TypeError). `for (const x in obj)` is fine — the loop does not
  assign the binding.
- The running shell hot-reloads on QML file changes: a broken edit kills the
  live config load ("Failed to load configuration"), and the live test suite
  catches it in the shell log. Revert or finish an edit before walking away,
  and restart (`dhms restart quickshell`) after temporary experiments.
- **Typed contracts, not opaque bags:** bar-widget-facing members live on
  `Commons/BarSurface.qml` (Bar.qml's root extends it; internals-backed
  functions are `*Fn` hook closures Bar.qml assigns, so the contract stays
  callable without leaking internals); Style/Colors token groups are typed
  inline components (`SpacingGroup`, `FontGroup`, ...), never
  `property QtObject` bags. `tests/suites/qml.sh` guards both (member reads
  must resolve, hooks must be assigned, the ini must disable exactly the
  five documented checks) — adding a bar member or a group token means
  extending the type, and the suite fails until you do.

## 4. Verify live and report

Lint, run `bin/dhms restart quickshell` within the authorized task scope (it also
recreates `keepLoaded` services), read `quickshell log -p <config dir>`, exercise each
changed behaviour, then repeat the measurement. Recipes for bar, menu,
recorder, app-list, terminal-window and offline/unlock tests:
[live-tests.md](live-tests.md). Time anything the user waits for; adding up its
parts misses the script's own overhead.

Put toggles, config and test files back as they were. Report before/after
numbers with their conditions, and name anything not exercised live.
