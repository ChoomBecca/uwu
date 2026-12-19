import QtQuick
import QtQuick.Controls
import Quickshell.Bluetooth
import qs.components
import qs.services
import qs.services.core
import qs.style

DetailPane {
    id: root

    function subtitle(device: BluetoothDevice): string {
        if (device.pairing)
            return "Pairing…";
        if (device.state === BluetoothDeviceState.Connecting)
            return "Connecting…";
        if (device.state === BluetoothDeviceState.Disconnecting)
            return "Disconnecting…";
        if (device.connected)
            return "Connected";
        return device.paired ? "Paired" : "";
    }

    title: "Bluetooth"
    status: BluetoothService.discovering ? "Scanning…" : ""
    action: "refresh"
    actionEnabled: BluetoothService.enabled
    onActionTriggered: BluetoothService.rescan()

    ServiceUser {
        service: BluetoothService
        active: root.visible
    }

    ListView {
        anchors.fill: parent
        visible: BluetoothService.enabled
        clip: true
        spacing: Theme.space.sm
        boundsBehavior: Flickable.StopAtBounds
        model: BluetoothService.devices
        ScrollBar.vertical: ThinScrollBar {}

        delegate: ListRow {
            required property BluetoothDevice modelData

            width: ListView.view.width
            icon: "bluetooth"
            title: modelData.name || modelData.address
            subtitle: root.subtitle(modelData)
            trailing: modelData.batteryAvailable ? Math.round(modelData.battery * 100) + "%" : ""
            current: modelData.connected
            onClicked: BluetoothService.activate(modelData)
        }
    }

    StyledText {
        anchors.centerIn: parent
        visible: BluetoothService.enabled && BluetoothService.devices.length === 0
        text: "Looking for devices…"
        color: Theme.colors.textDim
    }

    Column {
        anchors.centerIn: parent
        visible: !BluetoothService.enabled
        spacing: Theme.space.md

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Bluetooth is off"
            color: Theme.colors.textDim
        }

        PillButton {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Turn on"
            onClicked: BluetoothService.toggle()
        }
    }
}
