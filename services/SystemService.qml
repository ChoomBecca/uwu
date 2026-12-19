pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int users: 0
    readonly property int historyLen: 90
    property bool ready: false

    property real cpu: 0
    property var cores: []
    property var cpuTemp: null
    property var gpu: null
    property var gpuTemp: null
    property real memTotal: 0
    property real memUsed: 0
    property real swapTotal: 0
    property real swapUsed: 0
    property real rx: 0
    property real tx: 0
    property var battery: null
    property var disks: []
    property var procs: []

    property var cpuHistory: []
    property var rxHistory: []
    property var txHistory: []

    function acquire(): void {
        root.users++;
    }

    function release(): void {
        root.users = Math.max(0, root.users - 1);
    }

    function push(list: var, value: real): var {
        return list.slice(list.length >= root.historyLen ? 1 : 0).concat([value]);
    }

    function apply(line: string): void {
        let d;
        try {
            d = JSON.parse(line);
        } catch (e) {
            console.warn("SystemService: bad line from stats.sh:", line.slice(0, 200));
            return;
        }
        root.cpu = (d.cpu[0] ?? 0) / 1000;
        root.cores = d.cpu.slice(1).map(v => v / 1000);
        root.cpuTemp = d.ctemp;
        root.gpu = d.gload === null ? null : d.gload / 100;
        root.gpuTemp = d.gtemp;
        root.memTotal = d.mem.total * 1024;
        root.memUsed = (d.mem.total - d.mem.avail) * 1024;
        root.swapTotal = d.mem.swapTotal * 1024;
        root.swapUsed = (d.mem.swapTotal - d.mem.swapFree) * 1024;
        root.rx = d.net.rx;
        root.tx = d.net.tx;
        root.battery = d.bat;
        root.disks = d.disks;
        root.procs = d.procs ?? [];
        root.cpuHistory = root.push(root.cpuHistory, root.cpu);
        root.rxHistory = root.push(root.rxHistory, root.rx);
        root.txHistory = root.push(root.txHistory, root.tx);
        root.ready = true;
    }

    function bytes(b: real, digits: int): string {
        const units = ["B", "KB", "MB", "GB", "TB"];
        let i = 0;
        while (b >= 1024 && i < units.length - 1) {
            b /= 1024;
            i++;
        }
        return b.toFixed(i === 0 ? 0 : digits) + " " + units[i];
    }

    function rate(b: real): string {
        return root.bytes(b, 1) + "/s";
    }

    function duration(s: int): string {
        const d = Math.floor(s / 86400);
        const h = Math.floor(s % 86400 / 3600);
        const m = Math.floor(s % 3600 / 60);
        return d > 0 ? d + "d " + h + "h" : h > 0 ? h + "h " + m + "m" : m + "m";
    }

    Process {
        running: root.users > 0
        command: ["setpriv", "--pdeathsig", "TERM", "bash", Quickshell.shellDir + "/scripts/stats.sh", "1"]
        stdout: SplitParser {
            onRead: line => root.apply(line)
        }
    }
}
