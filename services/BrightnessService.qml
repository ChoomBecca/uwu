pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services.core

Singleton {
    id: root

    property bool available: false
    property real value: 0
    property int pending: -1

    function setValue(v: real): void {
        if (!root.available)
            return;
        const pct = Math.max(1, Math.min(100, Math.round(v * 100)));
        root.value = pct / 100;
        root.pending = pct;
        root.flush();
    }

    function flush(): void {
        if (writer.running || root.pending < 0)
            return;
        writer.command = ["brightnessctl", "-c", "backlight", "-q", "set", root.pending + "%"];
        root.pending = -1;
        writer.running = true;
    }

    function parse(text: string): void {
        const fields = text.trim().split("\n")[0].split(",");
        const max = parseInt(fields[4]);
        root.available = max > 0;
        if (root.available && root.pending < 0 && !writer.running)
            root.value = Math.min(1, parseInt(fields[2]) / max);
    }

    WatchedCommand {
        id: watcher
        command: ["brightnessctl", "-c", "backlight", "-m"]
        watch: ["stdbuf", "-oL", "udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        onReceived: text => root.parse(text)
    }

    Process {
        id: writer
        onExited: {
            root.flush();
            watcher.refresh();
        }
    }
}
