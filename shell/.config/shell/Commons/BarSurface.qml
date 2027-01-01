import QtQuick

// The surface every bar widget reads: the contract between the bar plugin
// (plugins/bar/Bar.qml, whose root extends this type) and the qs.Ui
// components that receive it as `bar`. A typed contract lets qmllint
// resolve bar.* reads instead of seeing an opaque QtObject, and gives the
// dev gallery a real object to fake.
//
// Functions that need the bar's internals (panel switching, widget lookup,
// tooltips) are declared here as hooks: Bar.qml assigns a closure at
// instance level, so the contract stays callable without leaking internals.
Item {
  // Host-owned config (the `bar:` subtree of shell.json) and the shell
  // instance for shell-wide actions. The host supplies both at creation.
  required property var barConfig
  property var shell: null

  property string position: "top"
  readonly property bool vertical: position === "left" || position === "right"
  readonly property int barSize: vertical ? Style.bar.sizeVertical : Style.bar.sizeHorizontal

  // Resolves through fontconfig at paint time (Style.font.family defaults
  // to "monospace"), so changing the system font (via `dhms-font-set`)
  // updates the bar without a reload.
  property string fontFamily: Style.font.family

  // Theme-facing colors; Bar.qml rebinds foreground/barForeground to its
  // transparent-mode state. Defaults mirror Colors.bar so a bare surface
  // still reads sensibly.
  property color foreground: Colors.bar.text
  property color barForeground: Colors.bar.text
  property color background: Colors.bar.background
  property color urgent: Colors.bar.active

  property bool centerSectionRevealHeld: false
  property bool centerHoverRevealSuppressed: false
  // Whether the bar is hidden right now; widgets read it to hold off
  // animations and re-anchor. The bar sets it from its own state.
  property bool barHidden: false
  property var activePopout: null

  // Clickable bar widgets, registered by the widgets themselves; keyboard
  // navigation walks this list. The bar reassigns it on add/remove.
  property var clickTargets: []
  // Whether widgets may animate their foreground color changes.
  property bool foregroundAnimationEnabled: true
  // The normalized bar layout; Bar.qml binds it to the host config.
  property var layoutConfig: null

  function requestPopout(owner) {
    if (activePopout === owner)
      return ;

    if (activePopout) {
      if ("closeForPopoutSwitch" in activePopout)
        activePopout.closeForPopoutSwitch();
      else if ("close" in activePopout)
        activePopout.close();
    }
    activePopout = owner;
  }

  function releasePopout(owner) {
    if (activePopout === owner)
      activePopout = null;
  }

  // Internals-backed behavior; Bar.qml assigns the closures.
  property var switchPanelFromFn: null
  function switchPanelFrom(owner, direction) {
    return switchPanelFromFn ? switchPanelFromFn(owner, direction) : false
  }

  property var moduleWidgetsFn: null
  function moduleWidgets(pluginId) {
    return moduleWidgetsFn ? moduleWidgetsFn(pluginId) : []
  }

  property var findPanelWidgetFn: null
  function findPanelWidget(pluginId) {
    return findPanelWidgetFn ? findPanelWidgetFn(pluginId) : null
  }

  property var showTooltipFn: null
  function showTooltip(target, text) {
    if (showTooltipFn)
      showTooltipFn(target, text)
  }


  property var runFn: null
  function run(command) {
    if (runFn)
      return runFn(command)
  }

  property var hideTooltipFn: null
  function hideTooltip(target) {
    if (hideTooltipFn)
      hideTooltipFn(target)
  }

  property var targetBelongsToWindowFn: null
  function targetBelongsToWindow(target, window) {
    return targetBelongsToWindowFn ? targetBelongsToWindowFn(target, window) : false
  }
}