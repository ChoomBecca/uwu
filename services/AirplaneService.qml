pragma Singleton
import QtQuick
import Quickshell
import qs.services.core

Singleton {
    id: root

    property bool available: false
    property bool active: false

    function toggle(): void {
        if (!root.available)
            return;
        if (!root.active) {
            StateService.airplaneWifi = NetworkService.enabled;
            StateService.airplaneBluetooth = BluetoothService.enabled;
            Quickshell.execDetached(["rfkill", "block", "all"]);
            return;
        }
        const steps = ["rfkill unblock all"];
        if (!StateService.airplaneWifi || !StateService.airplaneBluetooth)
            steps.push("sleep 1");
        if (!StateService.airplaneWifi)
            steps.push("nmcli radio wifi off");
        if (!StateService.airplaneBluetooth)
            steps.push("bluetoothctl power off");
        Quickshell.execDetached(["sh", "-c", steps.join("; ")]);
    }

    function parse(text: string): void {
        let devices = [];
        try {
            devices = Object.values(JSON.parse(text))[0] ?? [];
        } catch (e) {}
        root.available = devices.length > 0;
        root.active = root.available && devices.every(d => d.soft === "blocked");
    }

    WatchedCommand {
        command: ["rfkill", "-J", "-o", "SOFT"]
        watch: ["stdbuf", "-oL", "rfkill", "event"]
        onReceived: text => root.parse(text)
    }
}
