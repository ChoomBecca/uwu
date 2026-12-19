import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    required property list<string> command
    required property list<string> watch
    property int debounce: 150
    property int retryMs: 5000
    property bool again: false

    signal received(string text)

    function refresh(): void {
        delay.restart();
    }

    Component.onCompleted: refresh()

    Process {
        id: snapshot
        command: root.command
        environment: ({ LC_ALL: "C" })
        stdout: StdioCollector {
            onStreamFinished: root.received(text)
        }
        onExited: {
            if (root.again) {
                root.again = false;
                running = true;
            }
        }
    }

    Process {
        id: monitor
        command: ["setpriv", "--pdeathsig", "TERM"].concat(root.watch)
        environment: ({ LC_ALL: "C" })
        running: true
        stdout: SplitParser {
            onRead: root.refresh()
        }
        onExited: retry.start()
    }

    Timer {
        id: retry
        interval: root.retryMs
        onTriggered: monitor.running = true
    }

    Timer {
        id: delay
        interval: root.debounce
        onTriggered: {
            if (snapshot.running)
                root.again = true;
            else
                snapshot.running = true;
        }
    }
}
