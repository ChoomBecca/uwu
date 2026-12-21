pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.style

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property int limit: 50
    property string query: ""
    property string searched: ""
    property var results: []
    readonly property bool busy: delay.running || fd.running

    function search(q: string): void {
        root.query = q;
        root.results = [];
        delay.restart();
    }

    function start(): void {
        root.searched = root.query;
        fd.running = root.query !== "";
    }

    function rank(text: string): var {
        const q = root.query.toLowerCase();
        return text.split("\n").filter(l => l)
            .map(p => ({ path: p, name: p.slice(p.lastIndexOf("/") + 1).toLowerCase() }))
            .sort((a, b) => b.name.startsWith(q) - a.name.startsWith(q) || a.path.length - b.path.length)
            .map(r => r.path);
    }

    Timer {
        id: delay
        interval: Theme.notch.searchDelay
        onTriggered: {
            if (fd.running)
                fd.running = false;
            else
                root.start();
        }
    }

    Process {
        id: fd
        command: ["fd", "--type", "f", "--fixed-strings", "--absolute-path", "--max-results", String(root.limit), "--", root.searched, root.home]
        stdout: StdioCollector {
            onStreamFinished: {
                if (root.searched === root.query)
                    root.results = root.rank(text);
            }
        }
        onExited: {
            if (root.searched !== root.query)
                root.start();
        }
    }
}
