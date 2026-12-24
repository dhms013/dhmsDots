import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import qs.Commons
import qs.Ui

// Shows an icon while `pkg-update --plan` finds updates. Checks at login, after
// every unlock and every 6 hours. A check stays pending until it succeeds: it
// waits for the network without polling, then retries every 30s if it fails.
//
// The bar exists once per monitor. Only the IPC owner's copy checks; it hands
// the result to the others.
BarWidget {
  id: root
  moduleName: "dhms.system-update"

  property int updateCount: 0
  property bool checkPending: false
  property bool checkAgain: false

  readonly property bool checksHere: ipcSettled && ipcOwner
  // Only a definite "no network" counts; without NetworkManager the state is
  // unknown and the check just tries.
  readonly property bool offline: Networking.connectivity === NetworkConnectivity.None
  readonly property var lockService: bar?.shell?.firstPartyServiceFor("dhms.lock") ?? null
  readonly property bool sessionLocked: lockService ? lockService.locked === true : false

  function refresh() {
    if (!checksHere) return
    checkPending = true
    startCheck()
  }

  function startCheck() {
    if (!checksHere || !checkPending || offline) return
    // A result already on its way may predate whatever asked for this check.
    if (updateProc.running) checkAgain = true
    else updateProc.running = true
  }

  function clear() { updateCount = 0 }

  function peers() {
    return bar && typeof bar.moduleWidgets === "function" ? bar.moduleWidgets(moduleName) : [root]
  }

  function readPlan(text) {
    var lines = String(text || "").trim().split("\n")
    var status = lines[lines.length - 1]
    if (status !== "done" && status !== "incomplete") return

    var count = lines.filter(function(line) { return line.indexOf("update\t") === 0 }).length
    // Without the AUR a smaller count proves nothing, so never lower it.
    if (status === "incomplete") count = Math.max(count, updateCount)
    var items = peers()
    for (var i = 0; i < items.length; i++) {
      if (items[i] && "updateCount" in items[i]) items[i].updateCount = count
    }
    checkPending = status === "incomplete"
  }

  // First check at login, or when this copy takes over from a removed monitor.
  onChecksHereChanged: if (checksHere) refresh()
  onOfflineChanged: startCheck()
  onSessionLockedChanged: if (!sessionLocked) refresh()

  // A monitor plugged in later starts from what the others already show.
  onIpcSettledChanged: {
    var items = peers()
    for (var i = 0; i < items.length; i++) {
      if (items[i] && items[i] !== root && items[i].updateCount > updateCount) updateCount = items[i].updateCount
    }
  }

  visible: updateCount > 0
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  IpcHandler {
    enabled: root.checksHere
    target: "dhms.system-update"

    function refresh(): void {
      root.refresh()
    }

    function clear(): void {
      root.broadcast("clear")
    }
  }

  Process {
    id: updateProc
    command: ["pkg-update", "--plan", "--tsv"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.readPlan(text)
    }
    onRunningChanged: {
      if (running || !root.checkAgain) return
      root.checkAgain = false
      Qt.callLater(root.refresh)
    }
  }

  Timer {
    interval: 30000
    repeat: true
    running: root.checksHere && root.checkPending && !root.offline && !updateProc.running
    onTriggered: root.startCheck()
  }

  Timer {
    interval: 21600000
    running: root.checksHere
    repeat: true
    onTriggered: root.refresh()
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\uf021"
    slotSize: Style.bar.statusSlot
    fontSize: Style.font.caption
    tooltipText: root.updateCount === 1 ? "1 update available" : root.updateCount + " updates available"
    onPressed: if (root.bar) root.bar.run("dhms-terminal dhms-update plan")
  }
}
