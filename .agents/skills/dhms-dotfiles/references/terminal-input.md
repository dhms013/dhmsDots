# Terminal input and clipboard

For copy, paste, scroll and shortcut problems where several layers handle the
same input: Hyprland -> foot -> Herdr -> a TUI such as Hermes.

## 1. Trace the exact action that fails

1. Establish which shortcut the user pressed and how they selected the text. If
   it isn't stated, check their keybinds for a custom shortcut before explaining
   defaults. `SUPER+C` and Ctrl+C take different paths here.
2. Read what each layer does with it:
   - Hyprland: `hypr/.config/hypr/keybindings.lua`. The universal clipboard binds
     send Ctrl+Insert to copy and Shift+Insert to paste in terminals.
   - foot: `[key-bindings]` in `foot/.config/foot/foot.ini`. Its copy action only
     copies foot's own selection and consumes the key.
   - Herdr: `mouse_capture` and `copy_on_select`; see `herdr --default-config`.
   - App: its mouse mode, copy key and what that key does without a selection.
3. Identify which layer owns the selection. Only that layer can copy it. An app
   that captures the mouse owns a plain drag, so the terminal has nothing to copy.
4. Treat "this key works, that one doesn't" as the main clue: compare what the
   two keys send. Fix the shortcut the user asked about instead of offering
   another workaround.

## 2. Know the trade-offs

- With app mouse capture off on the alternate screen, the wheel can arrive as
  Up/Down keys and step through prompt history. Mention this before suggesting
  that capture be turned off.
- Hermes TUI on Linux: drag then Ctrl+C copies the selection, `/copy [n]` copies
  a response, `/mouse on|off|wheel` sets capture, and PageUp/PageDown or
  Shift+Up/Down scroll. Without a selection, Ctrl+C clears the draft, interrupts
  the turn or exits.
- Shift+drag normally makes the terminal select instead of the app, but it can
  include neighboring multiplexer panes.

## 3. Bridge a shortcut safely

When an app's copy key is destructive without a selection, prove the state before
sending it:

1. Find the focused pane and its agent with `herdr pane list`. The Hyprland window
   title only shows that the window is Herdr.
2. Look for the app's selection color in
   `herdr pane read <pane> --source visible --format ansi`.
3. Confirm that color appears nowhere else in the app's theme, including menus and
   the cursor block. Send nothing if it isn't unique.
4. Send the key to that pane with `herdr pane send-keys <pane> ctrl+c`, not through
   the compositor, so it can't reach another window.

`bin/dhms-clipboard-copy-hermes` implements this. Extend it before
writing another bridge.

## 4. Verify

1. Save the clipboard text and restore it at the end.
2. Start a disposable session, `herdr --session <name>`, inside a private tmux
   server. Unset the inherited `HERDR_*` variables first, or commands reach the
   user's live session.
3. Simulate a drag with SGR mouse sequences through `herdr pane send-text`: press
   `ESC[<0;x;yM`, move `ESC[<32;x;yM`, release `ESC[<0;x;ym`.
4. Test with a selection, idle, with a typed draft and with a menu open. The last
   three must send nothing.
5. Reload Hyprland, check `hyprctl configerrors`, and use `hyprctl eval` to confirm
   its environment finds the script.
6. Stop and delete the test session.

Say plainly that the physical key press is untested until the user tries it, and
give one observation that separates a key-routing fault from a clipboard fault,
such as whether the highlight disappears.
