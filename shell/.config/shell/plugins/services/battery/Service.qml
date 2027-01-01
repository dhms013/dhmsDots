import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.Commons
import "BatteryModel.js" as BatteryModel

Item {
  id: root

  property var shell: null
  property string dotsPath: Quickshell.env("DHMSDOTS_PATH")

  readonly property int batteryThreshold: 10
  readonly property var batteryDevice: UPower.displayDevice
  readonly property int batteryPercentagePct: root.batteryDevice && root.batteryDevice.isPresent
    ? (root.batteryDevice.percentage > 0 && root.batteryDevice.percentage <= 1 ? Math.round(root.batteryDevice.percentage * 100) : root.batteryDevice.percentage)
    : -1
  readonly property bool batteryCharging: root.batteryDevice && root.batteryDevice.isPresent && root.batteryDevice.state === UPowerDeviceState.Charging
  readonly property color batteryColor: {
    var key = BatteryModel.colorKey(!!root.batteryDevice && root.batteryDevice.isPresent,
      root.batteryPercentagePct, root.batteryCharging)
    if (key === "urgent") return Colors.urgent
    if (key === "orange") return Colors.orange
    if (key === "accent") return Colors.accent
    return Colors.foreground
  }
  property string pendingPowerSource: ""

  PersistentProperties {
    id: persisted
    reloadableId: "dhms-battery"
    property bool notifiedLowBattery: false
  }

  function batteryPercentage() {
    return BatteryModel.batteryPercentage(UPower.displayDevice)
  }

  function isDischarging() {
    return BatteryModel.isDischarging(UPower.displayDevice, UPower.onBattery, UPowerDeviceState.Discharging)
  }

  function checkBattery() {
    var state = BatteryModel.shouldWarnLowBattery(UPower.displayDevice, UPower.onBattery, UPowerDeviceState.Discharging, batteryThreshold, persisted.notifiedLowBattery)
    persisted.notifiedLowBattery = state.notifiedLowBattery
    if (state.notify) sendLowBatteryWarning(state.level)
  }

  function sendLowBatteryWarning(level) {
    if (warningProcess.running) return
    warningProcess.command = [
      "dhms-battery-low",
      String(level)
    ]
    warningProcess.running = true
  }

  function applyPowerProfile() {
    pendingPowerSource = UPower.onBattery ? "battery" : "ac"
    if (!powerProfileProcess.running) runPendingPowerProfile()
  }

  function runPendingPowerProfile() {
    powerProfileProcess.command = ["dhms-powerprofiles-set", pendingPowerSource]
    pendingPowerSource = ""
    powerProfileProcess.running = true
  }

  Process { id: warningProcess }

  Process {
    id: powerProfileProcess
    onExited: if (root.pendingPowerSource !== "") root.runPendingPowerProfile()
  }

  Timer {
    interval: 30000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.checkBattery()
  }

  Connections {
    target: UPower
    function onOnBatteryChanged() {
      root.checkBattery()
      root.applyPowerProfile()
    }
  }
}
