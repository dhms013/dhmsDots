import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarIndicator {
    id: root

    property bool recording: false

    function refresh() {
        if (!root.bar || statusProc.running)
            return ;

        statusProc.command = ["pgrep", "--quiet", "-f", "^gpu-screen-recorder"];
        statusProc.running = true;
    }

    active: recording
    activeText: "󰻂"
    inactiveText: "󰻂"
    activeTooltipText: "Stop recording"
    inactiveTooltipText: "Screen Recording"
    onBarChanged: refresh()
    Component.onCompleted: refresh()
    onPressed: function() {
        if (root.bar)
            root.bar.run(root.recording ? "screenrecord --stop-recording" : "dhms-shell shell toggle dhms.menu '{\"menu\":\"trigger.capture.screenrecord\"}'");

    }

    // `screenrecord` asks for a refresh when it starts or stops; the poll only
    // catches a recorder that crashed or was started some other way.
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

    Connections {
        function onRefreshRequested() {
            root.refresh();
        }

        target: root.indicatorHost
        ignoreUnknownSignals: true
    }

    Process {
        id: statusProc

        onExited: function(exitCode) {
            root.recording = exitCode === 0;
        }
    }

}
