pragma Singleton
import QtQuick
import Quickshell
import qs.services.core

Singleton {
    id: root

    property bool available: false
    property string profile: ""
    property string previous: "balanced"
    readonly property bool saver: profile === "power-saver"

    function toggle(): void {
        if (!root.available)
            return;
        if (!root.saver)
            root.previous = root.profile;
        Quickshell.execDetached(["powerprofilesctl", "set", root.saver ? root.previous : "power-saver"]);
    }

    WatchedCommand {
        command: ["powerprofilesctl", "get"]
        watch: ["gdbus", "monitor", "--system", "--dest", "net.hadess.PowerProfiles"]
        onReceived: text => {
            root.profile = text.trim();
            root.available = root.profile !== "";
        }
    }
}
