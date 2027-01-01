import QtQuick
import Quickshell
import qs.Commons

// Base item every bar widget extends. Codifies the three properties the
// bar host injects into each widget slot:
//   bar         - the host Bar instance (foreground/background/run/etc).
//   moduleName  - widget's canonical id, used by the host registry to look
//                 up settings and to disambiguate inline IPC routes.
//   settings    - per-widget overrides read from shell.json's layout entry.
//
// Widgets are free to add their own properties, signals, and child items.
Item {
  id: root

  property BarSurface bar: null
  property string moduleName: ""
  property var settings: ({})

  // Bar geometry, lifted off the host. Widgets read these constantly to pick
  // between horizontal/vertical layouts; defining them on the base keeps the
  // `bar ? bar.x : fallback` ternary out of every widget body.
  readonly property bool vertical: bar ? bar.vertical : false
  readonly property int barSize: bar ? bar.barSize : Style.bar.sizeHorizontal

  // Run `method` on every live instance of this widget. An IPC target only
  // ever routes to one handler, but a bar surface exists per monitor, so the
  // instance that owns the target relays the call to its peers — otherwise a
  // refresh would land on a single screen and leave the others stale.
  function broadcast(method) {
    var items = bar && typeof bar.moduleWidgets === "function"
      ? bar.moduleWidgets(moduleName) : [root]
    for (let i = 0; i < items.length; i++) {
      if (items[i] && typeof items[i][method] === "function") items[i][method]()
    }
  }

  // Read a single value from this widget's inline shell.json entry, with a
  // fallback for missing/null values. Every widget that takes user-tunable
  // settings needs this; defining it once on the base keeps the wiring
  // consistent.
  function setting(name, fallback) {
    var value = settings ? settings[name] : undefined
    return value === undefined || value === null ? fallback : value
  }

  // IPC targets allow a single handler, but a bar widget exists once per
  // monitor, so every copy claiming its widget's target leaves only the first
  // one answering. Elect the primary screen's copy as owner and let it relay
  // to the focused monitor's copy, matching how shell.summon routes.
  readonly property string ipcScreenName: {
    var window = root.QsWindow.window
    var screen = window ? window.screen : null
    return screen ? String(screen.name || "") : ""
  }
  readonly property bool ipcOwner: {
    var screens = Quickshell.screens || []
    if (screens.length < 2) return true
    // Attached to a surface but the window is not resolved yet: stay silent
    // rather than race the other monitors for the target.
    if (root.ipcScreenName === "") return false
    return String(screens[0].name || "") === root.ipcScreenName
  }

  // `bar` is injected a tick after construction, so ownership is not knowable
  // on the first event-loop turns. Hold the handler back briefly instead of
  // letting two monitors race for the same target at startup.
  property bool ipcSettled: false

  Timer {
    interval: 50
    running: true
    onTriggered: root.ipcSettled = true
  }

  // The copy on the focused monitor, which is where a keyboard-summoned panel
  // belongs. Falls back to this copy outside a bar.
  function ipcPanel() {
    var target = bar && typeof bar.findPanelWidget === "function" ? bar.findPanelWidget(moduleName) : null
    return target || root
  }

  // The bar's routing target may be a wrapper around the panel, so drive the
  // lifecycle through opened/open/close rather than assuming toggle().
  function ipcTogglePanel() {
    var target = root.ipcPanel()
    if (target.opened === true) target.close()
    else target.open()
  }
}
