// Tests for the shell's plain-JS models. Usage: models.cjs <shell dir> <test>
const fs = require("fs"), path = require("path"), vm = require("vm"), assert = require("assert")
const [, , root, name] = process.argv

function load(file) {
  // `.pragma` and `.import` are QML syntax, not JavaScript.
  const source = fs.readFileSync(path.join(root, file), "utf8").replace(/^\.(pragma|import).*$/gm, "")
  const context = { module: { exports: {} }, console }
  vm.runInNewContext(source, context, { filename: file })
  return { ...context.module.exports, globals: context }
}
// Values from another VM context have other prototypes, so compare as JSON.
// A missing message must not crash the assertion machinery when the values
// differ (Node rejects undefined messages); default to showing both values.
const same = (a, b, what) =>
  assert.strictEqual(JSON.stringify(a), JSON.stringify(b),
    what || `expected ${JSON.stringify(b)}, got ${JSON.stringify(a)}`)

const tests = {
  load() {
    const files = fs.readdirSync(root, { recursive: true }).filter(f => f.endsWith(".js"))
    assert(files.length > 15, "found the models")
    for (const file of files) {
      if (!/module\.exports/.test(fs.readFileSync(path.join(root, file), "utf8"))) continue
      const { globals, ...model } = load(file)
      for (const key in model) assert.notStrictEqual(model[key], undefined, `${file} exports ${key}, which is undefined`)
    }
  },
  calculator() {
    const { evaluate } = load("plugins/menu/Calculator.js").globals
    same(evaluate("2+3*4"), "14")
    same(evaluate("(2+3)*4"), "20")
    same(evaluate("-2**2"), "-4")
    same(evaluate("2**3**2"), "512")
    same(evaluate("1/0"), null, "division by zero")
    same(evaluate("alert(1)"), null, "not arithmetic")
    same(evaluate("2+"), null, "unfinished")
  },
  appSearch() {
    const m = load("services/AppSearch.js")
    const apps = [{ name: "Files", id: "nautilus" }, { name: "Firefox", id: "firefox" }, { name: "Hidden", noDisplay: true },
      { name: "Visual Studio Code", id: "code" }]
    const find = q => m.sortedEntries(apps, q).map(r => r.entry.name)
    same(find(""), ["Files", "Firefox", "Visual Studio Code"], "sorted, hidden apps left out")
    same(find("fire"), ["Firefox"])
    same(find("vsc"), ["Visual Studio Code"], "acronym")
    same(find("zzz"), [])
  },
  battery() {
    const m = load("plugins/services/battery/BatteryModel.js")
    const low = { isPresent: true, percentage: 0.1, state: 2 }
    same(m.shouldWarnLowBattery(low, true, 2, 10, false).notify, true)
    same(m.shouldWarnLowBattery(low, true, 2, 10, true).notify, false, "warns once")
    same(m.shouldWarnLowBattery(low, false, 2, 10, false).notify, false, "plugged in")
    same(m.batteryPercentage(null), -1, "the PC has no battery")
    same(m.colorKey(false, -1, false), "foreground", "no battery stays neutral, not urgent")
    same(m.colorKey(true, 5, false), "urgent")
    same(m.colorKey(true, 15, false), "orange")
    same(m.colorKey(true, 50, true), "accent")
    same(m.colorKey(true, 50, false), "foreground")
    const p = load("plugins/panels/power/Model.js")
    same(p.modeLabel({ isPresent: true, percentage: 0.8, state: 5 }, false, { PendingCharge: 5 }), "Threshold")
    same(p.batteryIcon({ isPresent: false }, false, {}), "")
    same(p.noBatteryIcon(), "󰚥", "machines without a battery still show the power widget")
  },
  monitor() {
    const m = load("plugins/panels/monitor/Model.js")
    same(m.cleanScale(1, 1920, 1080), "1")
    same(m.cleanScale(0, 1920, 1080), "")
    const scale = Number(m.cleanScale(1.5, 1920, 1080))
    assert(Number.isInteger(1920 / scale) && Number.isInteger(1080 / scale), "whole logical pixels")
    same(m.clampBrightness(0), 1, "never fully dark")
    same(m.parseDisplays("broken").enabledDisplayCount, 0)
  },
  notifications() {
    const m = load("plugins/notifications/NotificationLogic.js")
    const row = m.snapshotOf({ id: 3, summary: "Hi", appName: "a", hints: { "dhms-exec": "mpv x" }, urgency: 1 }, 1000)
    same(row.exec, "mpv x")
    same(m.parsePopupFiles(m.serializePopup(row, 1) + "\n{torn", 1).length, 1, "a torn file is skipped")
    same(m.popupExpired({ timestamp: 0 }, 5000, 6000), true)
    same(m.popupExpired({ timestamp: 0 }, 0, 6000), false, "critical ones stay")
    same(m.parseSettings("{").error, true)
    same(m.localImageFile("file:///tmp/a%20b.png"), "/tmp/a b.png")
  },
  clipboard() {
    const m = load("plugins/clipboard/ClipboardHistory.js")
    let history = m.addEntry([], "one")
    history = m.addEntry(history, "two")
    history = m.addEntry(history, "one")
    same(history.map(e => e.text), ["one", "two"], "a repeat moves to the front")
    same(m.addEntry(history, "three", 2).length, 2, "limit")
    same(m.parseHistory("broken"), [])
    same(m.displayRows(["abc", "xyz"], "XY").map(r => r.index), [1], "rows keep their history index")
    same(m.filePaths({ type: "text", text: "file:///tmp/a%20b" }), ["/tmp/a b"])
  },
  wifi() {
    const m = load("plugins/panels/wifiqr/Model.js")
    const qr = m.parseQrOutput("meta\twlan0\tWPA\tMy\tNet\n10\n01")
    same(qr.meta.ssid, "My\tNet", "tabs in the name")
    same(qr.matrix.size, 2)
    same(m.parseQrOutput("101\n01").matrix.size, 0, "not square")
    const n = load("plugins/panels/network/Model.js")
    if (n.parseBandStatus) same(n.parseBandStatus("band\t5\navailable\t2.4 5").available, ["2.4", "5"])
    if (n.decodeIwSsid) same(n.decodeIwSsid("caf\\xc3\\xa9"), "café")
    same(n.limitedSettleDelayMs("ethernet"), 10000, "wired needs a longer persistence window")
    same(n.limitedSettleDelayMs("wifi"), 3000)
    const cs = { Portal: "P", Limited: "L", Full: "F", None: "N" }
    same(n.connectivityState("ethernet", "L", cs, true, false), "unknown", "unsettled limited shows nothing")
    same(n.connectivityState("ethernet", "L", cs, true, true), "limited")
    same(n.connectivityState("ethernet", "P", cs, true, false), "portal", "a portal is shown immediately")
    same(n.connectionIcon("disconnected", 0, "none"), "󰤮", "a Wi-Fi-only machine shows Wi-Fi off")
    same(n.connectionIcon("disconnected", 0, "none", true), "󰈂", "a wired machine shows the cable off, not Wi-Fi")
    same(n.connectionIcon("ethernet", 0, "full", true), "󰈀")
    same(n.connectionIcon("ethernet", 0, "limited", true), "󰈂")
  },
  menu() {
    const m = load("plugins/menu/MenuModel.js")
    const parsed = JSON.parse(m.stripJsonc(fs.readFileSync(path.join(root, "plugins/menu/menu.jsonc"), "utf8")))
    assert(Object.keys(parsed).length > 5, "menu.jsonc parses")
    same(JSON.parse(m.stripJsonc('// note\n{"a": "http://x",\n}')), { a: "http://x" }, "links are not comments")
  },
  osd() {
    const m = load("plugins/osd/OsdModel.js")
    same(m.stateForShow("volume", "", "150", "100", "", "").value, 100, "clamped")
    same(m.stateForShow("volume", "", "50", "100", "", "").message, "50%")
    same(m.stateForShow("", "Hello", "", "", "", "x").duration, 1200, "bad duration")
  },
}
assert(tests[name], `no test named ${name}`)
tests[name]()
