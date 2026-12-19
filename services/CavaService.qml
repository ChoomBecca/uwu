pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property int bars: 4
    readonly property int fps: 24
    readonly property int steps: 9
    property var levels: Array(bars).fill(0)
    property bool available: true
    property int users: 0

    function acquire(): void {
        root.users++;
    }

    function release(): void {
        root.users = Math.max(0, root.users - 1);
    }

    function parse(line: string): void {
        const next = line.split(";").filter(x => x !== "").map(x => Math.round(Math.min(100, parseInt(x)) / 100 * root.steps));
        if (next.length === root.bars && next.some((v, i) => v !== root.levels[i]))
            root.levels = next;
    }

    Process {
        running: root.users > 0 && root.available
        command: ["setpriv", "--pdeathsig", "TERM", "bash", Quickshell.shellDir + "/scripts/cava.sh", String(root.bars), String(root.fps)]
        stdout: SplitParser {
            onRead: line => root.parse(line)
        }
        onExited: code => {
            root.levels = Array(root.bars).fill(0);
            if (code === 127) {
                root.available = false;
                console.warn("CavaService: cava not installed");
            }
        }
    }
}
