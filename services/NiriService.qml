pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.style

Singleton {
    id: root

    property var workspaces: []
    property var windows: []
    property string awaited: ""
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

    function expect(appId: string): void {
        root.awaited = appId.toLowerCase();
        expectTimer.restart();
    }

    function update(window: var): void {
        if (root.awaited && (window.app_id ?? "").toLowerCase() === root.awaited) {
            root.awaited = "";
            root.focusWindow(window.id);
        }
        const known = root.windows.some(w => w.id === window.id);
        root.windows = known ? root.windows.map(w => w.id === window.id ? window : w) : root.windows.concat([window]);
    }

    function focusWindow(id: int): void {
        Quickshell.execDetached(["niri", "msg", "action", "focus-window", "--id", String(id)]);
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
        else if (event.WindowsChanged)
            root.windows = event.WindowsChanged.windows;
        else if (event.WindowOpenedOrChanged)
            root.update(event.WindowOpenedOrChanged.window);
        else if (event.WindowClosed)
            root.windows = root.windows.filter(w => w.id !== event.WindowClosed.id);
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
        id: expectTimer
        interval: Theme.notch.focusWait
        onTriggered: root.awaited = ""
    }

    Timer {
        id: retry
        interval: root.retryMs
        onTriggered: stream.running = true
    }
}
