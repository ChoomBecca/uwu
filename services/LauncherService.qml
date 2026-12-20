pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.style

Singleton {
    id: root

    property bool open: false
    property string screenName: ""
    property string query: ""
    property int current: 0
    readonly property int maxRows: 6

    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay && a.name)
    readonly property var results: {
        const q = query.trim().toLowerCase();
        if (!q)
            return [];
        return apps.map(a => ({ app: a, score: score(a, q) * 10 + usage(a) }))
            .filter(r => r.score >= 10)
            .sort((a, b) => b.score - a.score || a.app.name.localeCompare(b.app.name))
            .slice(0, maxRows)
            .map(r => r.app);
    }

    function fuzzy(text: string, q: string): bool {
        let i = 0;
        for (const c of text) {
            if (c === q[i])
                i++;
            if (i === q.length)
                return true;
        }
        return false;
    }

    function score(app: DesktopEntry, q: string): int {
        const name = app.name.toLowerCase();
        if (name.startsWith(q))
            return 5;
        if (name.split(/[\s\-_.]+/).some(w => w.startsWith(q)))
            return 4;
        if (name.includes(q))
            return 3;
        if ([app.genericName, app.comment, ...app.keywords].join(" ").toLowerCase().includes(q))
            return 2;
        return root.fuzzy(name, q) ? 1 : 0;
    }

    function usage(app: DesktopEntry): real {
        const entry = StateService.launches[app.id];
        if (!entry)
            return 0;
        const days = (Date.now() - entry.last) / 86400000;
        return Math.min(9, Math.log2(1 + entry.count) * Math.exp(-days / Theme.notch.launchDecayDays));
    }

    function show(name: string): void {
        root.query = "";
        root.current = 0;
        root.screenName = name;
        root.open = true;
    }

    function hide(): void {
        root.open = false;
    }

    function toggle(name: string): void {
        if (root.open)
            root.hide();
        else
            root.show(name);
    }

    function move(step: int): void {
        if (root.results.length)
            root.current = (root.current + step + root.results.length) % root.results.length;
    }

    function launch(app: DesktopEntry): void {
        const target = app ?? root.results[root.current];
        if (!target)
            return;
        const entry = StateService.launches[target.id] ?? { count: 0 };
        StateService.launches = Object.assign({}, StateService.launches, { [target.id]: { count: entry.count + 1, last: Date.now() } });
        target.execute();
        root.hide();
    }

    onQueryChanged: current = 0

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            root.toggle(NiriService.focusedOutput);
        }
    }
}
