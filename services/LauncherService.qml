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
    readonly property string searchUrl: "https://www.ecosia.org/search?q="
    readonly property var commands: ({
        wallpaper: {
            empty: () => "No wallpapers, set the folder in WallpaperService.qml"
        },
        web: {
            empty: () => "Type to search the web",
            items: q => q ? [{ label: "Search “" + q + "”" }] : [],
            run: () => OpenService.open(root.searchUrl + encodeURIComponent(root.argument), false)
        },
        win: {
            empty: q => q ? "No windows match “" + q + "”" : "No open windows",
            items: q => NiriService.windows
                .filter(w => ((w.title ?? "") + " " + (w.app_id ?? "")).toLowerCase().includes(q.toLowerCase()))
                .slice(0, root.maxRows)
                .map(w => ({ label: w.title || w.app_id, source: Quickshell.iconPath(DesktopEntries.heuristicLookup(w.app_id)?.icon ?? "", true), fallback: "app", id: w.id })),
            run: item => NiriService.focusWindow(item.id)
        },
        kill: {
            hold: true,
            open: () => ProcessService.refresh(),
            empty: q => "No processes match “" + q + "”",
            items: q => ProcessService.list
                .filter(p => p.name.toLowerCase().includes(q.toLowerCase()))
                .slice(0, root.maxRows)
                .map(p => ({ label: p.name, detail: SystemService.bytes(p.rss, 0), pid: p.pid })),
            run: item => ProcessService.kill(item.pid)
        },
        files: {
            type: q => FileService.search(q),
            empty: q => !q ? "Type to search files" : FileService.busy ? "Searching" : "No files match “" + q + "”",
            items: () => FileService.results
                .slice(0, root.maxRows)
                .map(p => ({ label: p.slice(p.lastIndexOf("/") + 1), detail: p.slice(0, p.lastIndexOf("/")).replace(FileService.home, "~"), path: p })),
            run: item => OpenService.open(item.path, true)
        }
    })
    readonly property var names: Object.keys(commands)
    readonly property bool commanding: query.trim().startsWith(">")
    readonly property string line: commanding ? query.trim().slice(1).trim() : ""
    readonly property string command: line.split(" ")[0].toLowerCase()
    readonly property string argument: line.slice(command.length).trim()
    readonly property string active: names.includes(command) ? command : ""
    readonly property var spec: active ? commands[active] : null
    readonly property var matches: commanding && !active ? names.filter(c => c.startsWith(command)) : []
    readonly property var items: spec?.items ? spec.items(argument) : []
    readonly property int count: !commanding ? results.length : active ? items.length : matches.length
    property string opened: ""
    property string typed: ""
    readonly property string emptyText: spec ? spec.empty(argument) : commanding ? "No command “" + command + "”" : "No apps match “" + query + "”"

    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay && a.name)
    readonly property var results: {
        const q = query.trim().toLowerCase();
        if (!q || root.commanding)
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
        if (root.count)
            root.current = (root.current + step + root.count) % root.count;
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

    function sync(): void {
        const changed = root.active !== root.opened;
        if (changed) {
            root.opened = root.active;
            root.spec?.open?.();
        }
        if (changed || root.argument !== root.typed) {
            root.typed = root.argument;
            root.spec?.type?.(root.argument);
        }
    }

    function activate(item: var): void {
        const target = item ?? root.items[root.current];
        if (!target || !root.spec?.run)
            return;
        root.spec.run(target);
        root.hide();
    }

    onQueryChanged: {
        current = 0;
        Qt.callLater(root.sync);
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            root.toggle(NiriService.focusedOutput);
        }
    }
}
