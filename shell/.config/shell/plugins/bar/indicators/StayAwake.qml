import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarIndicator {
    id: root

    // The dhms.idle service is disabled in this setup; idle locking runs as
    // system hypridle and flips with the `toggle-idle` script. The indicator
    // mirrors that process instead of a service.
    property bool hypridleRunning: true

    function refresh() {
        if (!hypridleProbe.running)
            hypridleProbe.running = true;

    }

    function toggle() {
        Util.execDetached("toggle-idle");
        // hypridle takes a beat to appear/disappear; re-probe shortly after.
        probeRestart.restart();
    }

    active: !root.hypridleRunning
    activeText: "󰅶"
    inactiveText: "󰅶"
    activeTooltipText: "Stay Awake — idle lock off"
    inactiveTooltipText: "Allow Idle Lock"
    onPressed: function() {
        root.toggle();
    }
    Component.onCompleted: refresh()

    Process {
        id: hypridleProbe

        command: ["pgrep", "--quiet", "-x", "hypridle"]
        onExited: function(exitCode) {
            root.hypridleRunning = exitCode === 0;
        }
    }

    Connections {
        function onRefreshRequested() {
            root.refresh();
        }

        target: root.indicatorHost
        ignoreUnknownSignals: true
    }

    // `toggle-idle` asks for a refresh; the poll only catches a hypridle that
    // crashed or was started or stopped some other way.
    Timer {
        interval: 10000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Timer {
        id: probeRestart

        interval: 600
        onTriggered: root.refresh()
    }

}
