pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int count: 0
    property string status: "checking"
    property date checkedAt: new Date()
    readonly property int intervalMs: 3600000

    Process {
        id: check
        command: ["sh", "-c", "command -v checkupdates >/dev/null || exit 127; checkupdates --nocolor"]
        stdout: StdioCollector {
            onStreamFinished: root.count = text.split("\n").filter(l => l.trim()).length
        }
        onExited: code => {
            root.checkedAt = new Date();
            root.status = code === 0 || code === 2 ? "ok" : code === 127 ? "missing" : "error";
            if (code === 2)
                root.count = 0;
        }
    }

    Timer {
        interval: root.intervalMs
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: check.running = true
    }
}
