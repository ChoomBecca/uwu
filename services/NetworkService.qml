pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services.core
import qs.style

Singleton {
    id: root

    property bool available: false
    property bool enabled: false
    property string ssid: ""

    property var networks: []
    property bool scanning: false
    property string connecting: ""
    property string failed: ""
    property bool fresh: false
    property int users: 0

    function acquire(): void {
        root.users++;
        root.scan();
    }

    function release(): void {
        root.users = Math.max(0, root.users - 1);
    }

    function toggle(): void {
        if (root.available)
            Quickshell.execDetached(["nmcli", "radio", "wifi", root.enabled ? "off" : "on"]);
    }

    function fields(line: string): list<string> {
        const out = [""];
        let escaped = false;
        for (const c of line) {
            if (escaped) {
                out[out.length - 1] += c;
                escaped = false;
            } else if (c === "\\") {
                escaped = true;
            } else if (c === ":") {
                out.push("");
            } else {
                out[out.length - 1] += c;
            }
        }
        return out;
    }

    function parse(text: string): void {
        const lines = text.trim().split("\n");
        const up = lines.map(root.fields).find(f => f[0] === "wifi" && f[1] === "connected");
        root.enabled = lines[0] === "enabled";
        root.available = lines.some(l => l.startsWith("wifi:"));
        root.ssid = up ? up[2] : "";
        if (root.users > 0)
            root.list(false);
    }

    function parseNetworks(text: string): void {
        const [scan, saved] = text.split("---\n");
        const known = (saved ?? "").trim().split("\n").map(root.fields).filter(f => f[1] === "802-11-wireless").map(f => f[0]);
        const bySsid = {};
        for (const line of scan.trim().split("\n")) {
            const [inUse, signal, security, name] = root.fields(line);
            if (!name)
                continue;
            const entry = {
                ssid: name,
                signal: parseInt(signal) || 0,
                secure: security !== "" && security !== "--",
                active: inUse === "*",
                known: known.includes(name)
            };
            const prev = bySsid[name];
            if (!prev || entry.active || (!prev.active && entry.signal > prev.signal))
                bySsid[name] = entry;
        }
        root.networks = Object.values(bySsid).sort((a, b) => b.active - a.active || b.signal - a.signal);
    }

    function list(rescan: bool): void {
        if (lister.running)
            return;
        root.scanning = rescan;
        lister.command = ["sh", "-c", "nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list --rescan \"$1\"; echo ---; nmcli -t -f NAME,TYPE connection show", "sh", rescan ? "yes" : "no"];
        lister.running = true;
    }

    function scan(): void {
        if (root.enabled)
            root.list(true);
    }

    function connect(network: var, password: string): void {
        if (connector.running)
            return;
        root.failed = "";
        root.connecting = network.ssid;
        root.fresh = !network.known;
        if (!network.known)
            connector.command = ["nmcli", "device", "wifi", "connect", network.ssid].concat(password ? ["password", password] : []);
        else if (password)
            connector.command = ["sh", "-c", "nmcli connection modify id \"$1\" wifi-sec.psk \"$2\" && nmcli connection up id \"$1\"", "sh", network.ssid, password];
        else
            connector.command = ["nmcli", "connection", "up", "id", network.ssid];
        connector.running = true;
    }

    function disconnect(): void {
        if (root.ssid)
            Quickshell.execDetached(["nmcli", "connection", "down", "id", root.ssid]);
    }

    WatchedCommand {
        command: ["sh", "-c", "nmcli -t -f WIFI general; nmcli -t -f TYPE,STATE,CONNECTION device"]
        watch: ["nmcli", "monitor"]
        onReceived: text => root.parse(text)
    }

    Process {
        id: lister
        environment: ({ LC_ALL: "C" })
        stdout: StdioCollector {
            onStreamFinished: root.parseNetworks(text)
        }
        onExited: root.scanning = false
    }

    Process {
        id: connector
        environment: ({ LC_ALL: "C" })
        onExited: code => {
            if (code !== 0) {
                root.failed = root.connecting;
                if (root.fresh)
                    Quickshell.execDetached(["nmcli", "connection", "delete", "id", root.connecting]);
            }
            root.connecting = "";
            root.list(false);
        }
    }

    Timer {
        interval: Theme.panel.scanMs
        repeat: true
        running: root.users > 0 && root.enabled
        onTriggered: root.scan()
    }
}
