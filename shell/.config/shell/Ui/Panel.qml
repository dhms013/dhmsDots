import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

// Base item for plugin popup widgets. Many first-party plugins expose a bar
// button plus a popup from one QML entry point; this base owns the shared
// IPC-backed open/close lifecycle while implementations own button behavior,
// keyboard navigation, and content.
Item {
  id: root

  property BarSurface bar: null
  property string moduleName: ""
  property var settings: ({})
  property string ipcTarget: ""
  property bool manageIpc: true
  property alias controller: panelController
  property bool popoutSwitching: false
  property bool popoutSwitchClosing: false
  readonly property bool opened: panelController.open
  readonly property color barForeground: bar ? bar.barForeground : Colors.foreground

  // A panel installed in the bar exists once per monitor, so every copy would
  // claim the same IPC target and only the first one would ever answer.
  // Let one copy own the target (the primary screen's) and forward lifecycle
  // calls to the copy on the focused monitor, the routing shell.summon uses.
  // Panels outside a bar (panel loader, overlays) have no bar and keep theirs.
  readonly property string panelScreenName: {
    var window = root.QsWindow.window
    var screen = window ? window.screen : null
    return screen ? String(screen.name || "") : ""
  }
  readonly property bool panelIpcOwner: {
    if (!root.bar) return true
    var screens = Quickshell.screens || []
    if (screens.length < 2) return true
    // In a bar but the window is not attached yet: stay silent rather than
    // race the other monitors for the target.
    if (root.panelScreenName === "") return false
    return String(screens[0].name || "") === root.panelScreenName
  }

  function ipcPanel() {
    var target = root.bar && typeof root.bar.findPanelWidget === "function"
      ? root.bar.findPanelWidget(root.moduleName) : null
    return target || root
  }

  // The bar's routing target is the bar-widget root, which may be a wrapper
  // around the panel (weather) rather than the Panel itself, so drive the
  // lifecycle through opened/open/close instead of assuming toggle().
  function ipcTogglePanel() {
    var target = root.ipcPanel()
    if (target.opened === true) target.close()
    else target.open()
  }

  function open() { panelController.show() }
  function close() { panelController.hide() }
  function closeForPopoutSwitch() {
    popoutSwitchClosing = true
    close()
    Qt.callLater(function() { popoutSwitchClosing = false })
  }
  function toggle() { opened ? close() : open() }
  function switchPanel(direction) {
    if (bar && typeof bar.switchPanelFrom === "function") return bar.switchPanelFrom(root, direction)
    return false
  }

  // Read a single value from this panel's inline shell.json entry, with a
  // fallback for missing/null values. Matches BarWidget.setting().
  function setting(name, fallback) {
    var value = settings ? settings[name] : undefined
    return value === undefined || value === null ? fallback : value
  }

  PanelController {
    id: panelController
  }

  // A bar widget's `bar` is injected a tick after construction, so ownership
  // is not knowable on the first event-loop turns. Hold the handler back
  // briefly rather than let two monitors race for the same target at startup.
  property bool ipcSettled: false

  Timer {
    interval: 50
    running: true
    onTriggered: root.ipcSettled = true
  }

  IpcHandler {
    enabled: root.manageIpc && root.ipcTarget !== "" && root.ipcSettled && root.panelIpcOwner
    target: root.ipcTarget

    function open(): void { root.ipcPanel().open() }
    function close(): void { root.ipcPanel().close() }
    function show(): void { root.ipcPanel().open() }
    function hide(): void { root.ipcPanel().close() }
    function toggle(): void { root.ipcTogglePanel() }
  }

}
