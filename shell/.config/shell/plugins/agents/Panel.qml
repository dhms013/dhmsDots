pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

// Agent usage at a glance: one section per agent with a live subscription,
// each rate limit as a bar of what is used, the room left, and when it
// resets. Read-only by design — the panel never signs in, signs out, stars,
// or launches anything. All extraction happens behind
// dhms-agent-usage-update; Main.qml discovers the records it writes and this
// file only draws them.
Panel {
  id: root
  moduleName: "dhms.agents"
  ipcTarget: "dhms.agents"
  manageIpc: false

  // Only agents that meter something: an agent with nothing but local
  // history, or one whose sign-in has lapsed, has no answer to "how much
  // room is left" and does not belong in this panel.
  readonly property var providers: usage.subscribedProviders.filter(function(provider) {
    if (provider.ready !== true) return false
    return (provider.limits && provider.limits.length > 0) || !!provider.balance || !!provider.spend
  })

  readonly property color foreground: bar ? bar.foreground : Colors.foreground
  readonly property color urgent: bar ? bar.urgent : Colors.urgent
  readonly property color dim: Qt.darker(foreground, 1.55)
  readonly property color track: Qt.rgba(foreground.r, foreground.g, foreground.b, 0.14)
  readonly property string fontFamily: bar ? bar.fontFamily : Style.font.family

  // The bar mark turns urgent once anything is nearly spent.
  readonly property bool alarming: {
    for (let i = 0; i < providers.length; i++) {
      let limits = providers[i].limits || []
      for (let j = 0; j < limits.length; j++)
        if (usedFraction(limits[j]) >= 0.9) return true
    }
    return false
  }

  Main {
    id: usage
    settings: root.settings
  }

  // A limit resets at a fixed moment, so show the clock time rather than a
  // countdown that is only re-derived when the panel re-reads its records.
  // nowMs still drives the "reset due" flip between refreshes.
  property double nowMs: Date.now()

  Timer {
    interval: 30000
    repeat: true
    running: root.opened
    onTriggered: root.nowMs = Date.now()
  }

  onOpenedChanged: if (opened) {
    nowMs = Date.now()
    usage.refresh()
  }

  // ---------------------------------------------------------------- helpers

  function clamp01(value) {
    var n = Number(value)
    return isFinite(n) ? Math.max(0, Math.min(1, n)) : 0
  }

  // Collectors write `percent` as a 0..1 fraction of the window used.
  function usedFraction(limit) {
    return clamp01(limit ? limit.percent : 0)
  }

  function usedText(limit) {
    return Math.round(usedFraction(limit) * 100) + "% used"
  }

  function leftText(limit) {
    return Math.round((1 - usedFraction(limit)) * 100) + "% left"
  }

  function resetsText(limit) {
    var at = Date.parse(String(limit && limit.resetsAt || ""))
    if (!isFinite(at)) return ""
    if (at <= root.nowMs) return "reset due"

    var when = new Date(at)
    var now = new Date(root.nowMs)
    var sameDay = when.getFullYear() === now.getFullYear()
      && when.getMonth() === now.getMonth() && when.getDate() === now.getDate()
    if (sameDay) return "resets " + Qt.formatDateTime(when, "HH:mm")
    return "resets " + Qt.formatDateTime(when, "d MMM HH:mm")
  }

  function tokenText(value) {
    var n = Number(value)
    if (!isFinite(n) || n <= 0) return ""
    if (n >= 1e9) return (n / 1e9).toFixed(1) + "B"
    if (n >= 1e6) return (n / 1e6).toFixed(1) + "M"
    if (n >= 1e3) return (n / 1e3).toFixed(1) + "K"
    return String(Math.round(n))
  }

  // The recent-day window the collectors keep, summed.
  function weekTokens(provider) {
    var days = provider && provider.recentDays ? provider.recentDays : []
    var total = 0
    for (let i = 0; i < days.length; i++) total += Number(days[i] && days[i].messageCount) || 0
    return total
  }

  // Local token history, which says how much has been spent through the CLI
  // here even when the provider's own meter is all that is left.
  function statsText(provider) {
    var today = tokenText(provider && provider.todayTotalTokens)
    var week = tokenText(weekTokens(provider))
    if (today !== "" && week !== "") return today + " today · " + week + " this week"
    if (today !== "") return today + " today"
    if (week !== "") return week + " this week"
    return ""
  }

  function luminance(color) {
    function channel(value) { return value <= 0.03928 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4) }
    return 0.2126 * channel(color.r) + 0.7152 * channel(color.g) + 0.0722 * channel(color.b)
  }

  // Marks resolve by convention: assets/<id>.svg, with a -light twin for
  // light surfaces.
  function iconSource(provider) {
    var id = String(provider && (provider.iconId || provider.providerId) || "")
    var light = luminance(Colors.popups.background) >= 0.5
    return Qt.resolvedUrl("assets/" + id + (light ? "-light" : "") + ".svg")
  }

  function updatedText() {
    var newest = 0
    for (let i = 0; i < providers.length; i++)
      newest = Math.max(newest, Number(providers[i].limitsFetchedAt) || 0)
    if (newest <= 0) return ""
    var mins = Math.max(0, Math.round((root.nowMs - newest) / 60000))
    if (mins < 1) return "Updated just now"
    if (mins < 60) return "Updated " + mins + "m ago"
    return "Updated " + Math.floor(mins / 60) + "h ago"
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  // Bar panels are instantiated per monitor; the base class elects one owner
  // for the IPC target and routes lifecycle calls to the focused monitor.
  function refreshUsage() { usage.refresh() }

  IpcHandler {
    enabled: root.ipcSettled && root.panelIpcOwner
    target: root.ipcTarget

    function open(): void { root.ipcPanel().open() }
    function close(): void { root.ipcPanel().close() }
    function show(): void { root.ipcPanel().open() }
    function hide(): void { root.ipcPanel().close() }
    function toggle(): void { root.ipcTogglePanel() }
    function refresh(): string { root.refreshUsage(); return "ok" }
  }

  BarIconButton {
    id: button

    anchors.fill: parent
    bar: root.bar
    text: "󱚣"
    active: root.alarming
    tooltipText: "Agent usage"

    onPressed: function(buttonCode) {
      if (buttonCode === Qt.MiddleButton) usage.refresh()
      else root.toggle()
    }
  }

  KeyboardPanel {
    id: panel

    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(Style.space(360))
    contentHeight: panel.fittedContentHeight(contentColumn.implicitHeight)

    PanelKeyCatcher {
      id: keyCatcher

      anchors.fill: parent
      onCloseRequested: root.close()
      onActivateRequested: usage.refresh()
      onTextKey: function(text) {
        if (text === "r" || text === "R") usage.refresh()
      }

      Flickable {
        id: flick

        anchors.fill: parent
        contentWidth: width
        contentHeight: contentColumn.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height

        Column {
          id: contentColumn

          width: flick.width
          spacing: Style.spacing.xxl

          Repeater {
            model: root.providers

            delegate: Column {
              id: section

              required property var modelData

              width: contentColumn.width
              spacing: Style.spacing.lg

              // ---- Name on the left, plan and account on the right.
              Item {
                width: parent.width
                height: nameRow.implicitHeight

                Row {
                  id: nameRow

                  anchors.left: parent.left
                  anchors.verticalCenter: parent.verticalCenter
                  spacing: Style.spacing.md

                  Image {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Style.space(16)
                    height: Style.space(16)
                    sourceSize.width: Style.space(32)
                    sourceSize.height: Style.space(32)
                    source: root.iconSource(section.modelData)
                    fillMode: Image.PreserveAspectFit
                    visible: status !== Image.Error
                  }

                  Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: String(section.modelData.providerName || section.modelData.providerId)
                    color: root.foreground
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.subtitle
                    font.bold: true
                  }
                }

                Text {
                  anchors.right: parent.right
                  anchors.verticalCenter: parent.verticalCenter
                  width: Math.min(implicitWidth, parent.width - nameRow.width - Style.spacing.xl)
                  horizontalAlignment: Text.AlignRight
                  elide: Text.ElideMiddle
                  text: String(section.modelData.tierLabel || "")
                  visible: text !== ""
                  color: root.dim
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                }
              }

              // ---- Each window the provider meters: 5-hour, weekly, monthly.
              Repeater {
                model: section.modelData.limits || []

                delegate: Column {
                    id: columnOwner
                  required property var modelData

                  width: section.width
                  spacing: Style.spacing.sm

                  Item {
                    width: parent.width
                    height: limitLabel.implicitHeight

                    Text {
                      id: limitLabel

                      anchors.left: parent.left
                      text: String(columnOwner.modelData.label || "")
                      color: root.foreground
                      font.family: root.fontFamily
                      font.pixelSize: Style.font.bodySmall
                    }

                    Text {
                      anchors.right: parent.right
                      anchors.baseline: limitLabel.baseline
                      text: root.usedText(columnOwner.modelData)
                      color: root.usedFraction(columnOwner.modelData) >= 0.9 ? root.urgent : root.foreground
                      font.family: root.fontFamily
                      font.pixelSize: Style.font.bodySmall
                    }
                  }

                  // The meter fills with what is already spent.
                  Rectangle {
                    width: parent.width
                    height: Math.max(Style.space(5), Math.round(Style.spacing.controlHeight * 0.18))
                    radius: height / 2
                    color: root.track

                    Rectangle {
                      width: parent.width * root.usedFraction(columnOwner.modelData)
                      height: parent.height
                      radius: parent.radius
                      color: root.usedFraction(columnOwner.modelData) >= 0.9 ? root.urgent : Colors.accent

                      Behavior on width {
                        NumberAnimation { duration: Style.duration(160); easing.type: Easing.OutCubic }
                      }
                    }
                  }

                  Item {
                    width: parent.width
                    height: leftLabel.implicitHeight

                    Text {
                      id: leftLabel

                      anchors.left: parent.left
                      text: root.leftText(columnOwner.modelData)
                      color: root.dim
                      font.family: root.fontFamily
                      font.pixelSize: Style.font.caption
                    }

                    Text {
                      anchors.right: parent.right
                      anchors.baseline: leftLabel.baseline
                      text: root.resetsText(columnOwner.modelData)
                      color: root.dim
                      font.family: root.fontFamily
                      font.pixelSize: Style.font.caption
                    }
                  }
                }
              }

              Text {
                width: parent.width
                visible: text !== ""
                text: root.statsText(section.modelData)
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                elide: Text.ElideRight
              }
            }
          }

          // A machine where nothing reports a subscription yet.
          Text {
            width: parent.width
            visible: root.providers.length === 0
            text: "No active agent subscription. Limits show up once a provider reports them."
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
            wrapMode: Text.WordWrap
          }

          Item {
            width: parent.width
            height: Math.max(footer.implicitHeight, hint.implicitHeight)

            Text {
              id: footer

              anchors.left: parent.left
              anchors.verticalCenter: parent.verticalCenter
              text: root.updatedText()
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
            }

            Text {
              id: hint

              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              text: "r to refresh"
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
            }
          }
        }
      }
    }
  }
}
