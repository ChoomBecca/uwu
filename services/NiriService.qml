pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var workspaces: []
    readonly property string focusedOutput: workspaces.find(w => w.is_focused)?.output ?? ""
    readonly property int retryMs: 3000

    function activeIdx(output: string): int {
        const ws = root.workspaces.find(w => w.output === output && w.is_active);
        return ws ? ws.idx : 0;
    }

    function activate(id: int, focused: bool): void {
        const target = root.workspaces.find(w => w.id === id);
        if (!target)
            return;
        root.workspaces = root.workspaces.map(w => Object.assign({}, w, {
            is_active: w.output === target.output ? w.id === id : w.is_active,
            is_focused: focused ? w.id === id : w.is_focused
        }));
    }

    function handle(line: string): void {
        let event;
        try {
            event = JSON.parse(line);
        } catch (e) {
            return;
        }
        if (event.WorkspacesChanged)
            root.workspaces = event.WorkspacesChanged.workspaces;
        else if (event.WorkspaceActivated)
            root.activate(event.WorkspaceActivated.id, event.WorkspaceActivated.focused);
    }

    Process {
        id: stream
        command: ["setpriv", "--pdeathsig", "TERM", "niri", "msg", "--json", "event-stream"]
        running: true
        stdout: SplitParser {
            onRead: line => root.handle(line)
        }
        onExited: retry.start()
    }

    Timer {
        id: retry
        interval: root.retryMs
        onTriggered: stream.running = true
    }
}
