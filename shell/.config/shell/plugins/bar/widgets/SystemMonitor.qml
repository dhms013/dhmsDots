import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

// CPU + RAM readout. RAM shows physical used/total without swap
// (read from /proc/meminfo); CPU% is computed here from
// /proc/stat tick deltas between consecutive 1s samples, which is far
// smoother than the instantaneous top-style reading. Hovering reveals the
// per-core breakdown (2-column grid) plus separate RAM/Swap rows.
BarWidget {
  id: root
  moduleName: "dhms.system-monitor"

  property real cpuPct: 0
  property var corePcts: []
  property double ramUsedKb: 0
  property double ramTotalKb: 0
  property double swapUsedKb: 0
  property double swapTotalKb: 0
  property double prevIdle: -1
  property double prevTotal: 0
  property var prevCoreIdle: []
  property var prevCoreTotal: []
  property bool prevSampleSeen: false

  // The bar's showTooltip gates on this exact flag; without it hover never
  // promotes a pending tooltip.
  readonly property bool tooltipHovered: visible && hover.containsMouse

  property int loadOrangeThreshold: 70
  property int loadRedThreshold: 90

  readonly property color baseColor: root.bar ? root.bar.barForeground : Colors.foreground
  readonly property real ramFraction: ramTotalKb > 0 ? ramUsedKb / ramTotalKb : 0
  readonly property color cpuColor: colorForLoad(cpuPct)
  readonly property color memoryColor: colorForLoad(ramFraction * 100)

  readonly property string cpuLabel: "󰻠 " + Math.round(cpuPct) + "%"
  readonly property string memoryLabel: "  󰍛 " + formatUsed(ramUsedKb) + "/" + formatTotal(ramTotalKb)
  readonly property string tooltipText: coreTooltip() + "\n" +
    padL("RAM", 4) + " : " + formatUsed(ramUsedKb) + "/" + formatTotal(ramTotalKb) + "\n" +
    padL("Swap", 4) + " : " + formatUsed(swapUsedKb) + "/" + formatTotal(swapTotalKb)

  function colorForLoad(load) {
    return load > loadRedThreshold ? Colors.urgent
      : load > loadOrangeThreshold ? Colors.orange
      : baseColor
  }

  // The tooltip font is monospace, so fixed-width label/value fields keep the
  // colons and the values in exactly one column across every row (c8 vs c10,
  // RAM vs Swap): labels pad to 4, grid values to 5 where a second column
  // follows.
  function padL(s, w) {
    var out = String(s)
    while (out.length < w) out += " "
    return out
  }

  function formatUsed(kb) {
    if (!isFinite(kb) || kb < 0) kb = 0
    if (kb < 1024) return Math.round(kb) + "K"
    if (kb < 1024 * 1024) return (kb / 1024).toFixed(1) + "M"
    return (kb / (1024 * 1024)).toFixed(1) + "G"
  }

  function formatTotal(kb) {
    if (!isFinite(kb) || kb <= 0) return "—"
    var g = kb / (1024 * 1024)
    return g.toFixed(1).replace(/\.0$/, "") + "G"
  }

  // Sequential horizontal pairing like the user sketch: c0|c1 on the first
  // row, c2|c3 on the next. Labels and the first-column value are padded so
  // both halves start at fixed columns and every colon lines up vertically.
  function coreTooltip() {
    var lines = []
    var n = corePcts.length
    for (var r = 0; r < n; r += 2) {
      var left = padL("c" + r, 4) + " : " + padL(Math.round(corePcts[r]) + "%", 5)
      var right = r + 1 < n ? padL("c" + (r + 1), 4) + " : " + Math.round(corePcts[r + 1]) + "%" : ""
      lines.push(left + right)
    }
    return lines.join("\n")
  }

  function updateCpu(raw) {
    var lines = String(raw || "").split("\n")
    // Work on copies and commit once: in-place pushes/index writes on a var
    // array property never fire change notifications, so tooltipText would
    // freeze at its first evaluation.
    var nextCorePcts = corePcts.slice()
    var nextCoreIdle = prevCoreIdle.slice()
    var nextCoreTotal = prevCoreTotal.slice()
    var coresChanged = false

    // The cpu lines lead /proc/stat: the aggregate first, then cpu0..cpuN.
    for (var i = 0; i < lines.length && lines[i].indexOf("cpu") === 0; i++) {
      var fields = lines[i].trim().split(/\s+/)
      // Idle means idle PLUS iowait: btop and friends exclude iowait from
      // utilization, and this box accumulates enough of it that counting it
      // as busy would inflate the reading by tens of percent.
      var idle = Number(fields[4]) + Number(fields[5])
      var total = 0
      for (var f = 1; f < fields.length; f++) total += Number(fields[f])
      if (!isFinite(idle) || !isFinite(total)) continue

      if (fields[0] === "cpu") {
        if (prevIdle >= 0 && total > prevTotal) {
          var rawCpu = Math.max(0, Math.min(100, (1 - (idle - prevIdle) / (total - prevTotal)) * 100))
          // Exponential smoothing keeps the 1s samples from twitching while
          // still tracking real load within two or three ticks.
          cpuPct = prevSampleSeen ? cpuPct * 0.6 + rawCpu * 0.4 : rawCpu
          prevSampleSeen = true
        }
        prevIdle = idle
        prevTotal = total
        continue
      }

      var core = parseInt(fields[0].substring(3), 10)
      if (!isFinite(core) || core < 0) continue
      while (nextCoreIdle.length <= core) { nextCoreIdle.push(-1); nextCoreTotal.push(0); nextCorePcts.push(0); coresChanged = true }
      var pIdle = nextCoreIdle[core]
      var pTotal = nextCoreTotal[core]
      if (pIdle >= 0 && total > pTotal) {
        var rawCore = Math.max(0, Math.min(100, (1 - (idle - pIdle) / (total - pTotal)) * 100))
        var smoothed = nextCorePcts[core] * 0.6 + rawCore * 0.4
        if (Math.abs(smoothed - nextCorePcts[core]) >= 0.5) {
          nextCorePcts[core] = smoothed
          coresChanged = true
        }
      }
      nextCoreIdle[core] = idle
      nextCoreTotal[core] = total
    }

    prevCoreIdle = nextCoreIdle
    prevCoreTotal = nextCoreTotal
    if (coresChanged) corePcts = nextCorePcts
  }

  function updateMemory(raw) {
    var kb = {}
    var lines = String(raw || "").split("\n")
    for (var i = 0; i < lines.length; i++) {
      var match = lines[i].match(/^(MemTotal|MemAvailable|SwapTotal|SwapFree):\s+(\d+)/)
      if (match) kb[match[1]] = Number(match[2])
    }
    if (kb.MemTotal === undefined || kb.MemAvailable === undefined) return

    ramUsedKb = kb.MemTotal - kb.MemAvailable
    ramTotalKb = kb.MemTotal
    swapUsedKb = (kb.SwapTotal || 0) - (kb.SwapFree || 0)
    swapTotalKb = kb.SwapTotal || 0
  }

  visible: !vertical
  implicitWidth: visible ? labelRow.implicitWidth + Style.spacing.controlPaddingX * 2 : 0
  implicitHeight: barSize

  Behavior on implicitWidth {
    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
  }

  Item {
    anchors.fill: parent
    anchors.leftMargin: Style.space(8)
    anchors.rightMargin: Style.space(8)
    clip: true

    Row {
      id: labelRow
      anchors.verticalCenter: parent.verticalCenter
      anchors.left: parent.left

      Text {
        text: root.cpuLabel
        color: root.cpuColor
        font.family: root.bar ? root.bar.fontFamily : Style.font.family
        font.pixelSize: Style.font.bodySmall
        opacity: 0.85

        Behavior on color { ColorAnimation { duration: 250 } }
      }

      Text {
        text: root.memoryLabel
        color: root.memoryColor
        font.family: root.bar ? root.bar.fontFamily : Style.font.family
        font.pixelSize: Style.font.bodySmall
        opacity: 0.85

        Behavior on color { ColorAnimation { duration: 250 } }
      }
    }
  }

  MouseArea {
    id: hover
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    onClicked: if (root.bar) root.bar.run("dhms-terminal btop")
    onEntered: if (root.bar) root.bar.showTooltip(root, root.tooltipText)
    onExited: if (root.bar) root.bar.hideTooltip(root)
  }

  FileView {
    id: statFile
    path: "/proc/stat"
    onLoaded: root.updateCpu(text())
  }

  FileView {
    id: meminfoFile
    path: "/proc/meminfo"
    onLoaded: root.updateMemory(text())
  }

  // /proc raises no change events, so re-read it on a timer.
  Timer {
    interval: 1000
    running: root.visible
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      statFile.reload()
      meminfoFile.reload()
    }
  }
}
