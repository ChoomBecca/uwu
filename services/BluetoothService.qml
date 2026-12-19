pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth

Singleton {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property bool discovering: adapter?.discovering ?? false
    readonly property var connected: Bluetooth.devices.values.filter(d => d.connected)
    readonly property var devices: Bluetooth.devices.values
        .filter(d => d.paired || d.deviceName)
        .sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))
    property int users: 0

    function acquire(): void {
        root.users++;
        root.sync();
    }

    function release(): void {
        root.users = Math.max(0, root.users - 1);
        root.sync();
    }

    function sync(): void {
        const want = root.users > 0 && root.enabled;
        if (root.adapter && root.adapter.discovering !== want)
            root.adapter.discovering = want;
    }

    function rescan(): void {
        if (!root.adapter || !root.enabled)
            return;
        root.adapter.discovering = false;
        root.adapter.discovering = true;
    }

    function toggle(): void {
        if (root.available)
            Quickshell.execDetached(["bluetoothctl", "power", root.enabled ? "off" : "on"]);
    }

    function activate(device: BluetoothDevice): void {
        if (device.connected) {
            device.disconnect();
        } else if (device.paired) {
            device.connect();
        } else {
            device.trusted = true;
            device.pair();
        }
    }

    onEnabledChanged: sync()

    Instantiator {
        model: Bluetooth.devices

        Connections {
            required property BluetoothDevice modelData
            target: modelData

            function onPairedChanged() {
                if (modelData.paired && !modelData.connected)
                    modelData.connect();
            }
        }
    }
}
