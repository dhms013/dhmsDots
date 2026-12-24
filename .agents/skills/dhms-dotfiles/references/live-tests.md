# Live test recipes

Put multi-step tests in a scratch script and run it from a shell that has the
Wayland session's environment; `grim` fails without it.

- **Bar state:** `grim -g "X,Y WxH"` after each change, then stack the shots
  with `magick ... -append` and look at one image. Allow several seconds
  after a restart or layout switch; a busy machine renders late.
- **Menus** open on the focused monitor. Capture that one, or all of them.
- **Terminal windows:** find the window by class and title in
  `hyprctl -j clients`, and wait for the prompt's process (such as
  `gum confirm`) instead of a fixed sleep. Before each `wtype`, focus the
  window with `hyprctl dispatch 'hl.dsp.focus({ window = "address:<addr>" })'`
  and confirm it with `hyprctl -j activewindow`, because the user may be
  working and the keys would land in their window. Follow every choice to the
  window it should open, stopping at the password prompt. Close windows by the
  client's pid; `pkill -f <title>` can match the shell running the test.
- **Offline, server down, unlock:** do not cut the real network or lock the
  screen. Back up the widget, temporarily replace the bound property with a
  plain one set over a test IPC method, and point its command at a fake script
  that reads a mode file and logs each call. Check state and call counts, then
  restore the file in an `EXIT` trap, `cmp` it and restart the shell.
- **Recorder indicator:** `exec -a gpu-screen-recorder sleep 40` in a
  subshell fakes a recorder. For a real recording, put a `slurp` stand-in
  that prints a monitor's geometry first on `PATH`, then delete the video.
- **Bar position:** back up `shell.json`, change `.bar.position`, call
  `dhms-shell -q shell reloadConfig`, then restore it and `cmp`.
- **App list:** add a temporary `.desktop` file in
  `~/.local/share/applications`, check the Apps menu, then remove it.
- **Scripts using sudo or installers:** run them with a `PATH` of stand-ins
  that print their arguments, covering missing, stopped, running and failed
  install states.
- **Replaced parser:** feed the old script and the new function the same
  saved input and compare the numbers.
- **New log warnings:** before blaming the change, run the same steps on the
  `git show HEAD:<file>` version, more than once, since timing changes the
  count. Restore the edited file afterwards.
