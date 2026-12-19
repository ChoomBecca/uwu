import QtQuick
import QtQuick.Layouts
import qs.components
import qs.panels.right.widgets
import qs.services
import qs.style

ColumnLayout {
    id: root

    property bool open: false
    property string detail: ""

    spacing: Theme.space.gap
    onOpenChanged: if (!open) detail = ""

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true

        NotificationsWidget {
            anchors.fill: parent
            visible: !root.detail
        }

        WifiWidget {
            anchors.fill: parent
            visible: root.detail === "wifi"
            onBack: root.detail = ""
        }

        BluetoothWidget {
            anchors.fill: parent
            visible: root.detail === "bluetooth"
            onBack: root.detail = ""
        }

        AudioDevicesWidget {
            anchors.fill: parent
            visible: root.detail === "output" || root.detail === "input"
            input: root.detail === "input"
            onBack: root.detail = ""
        }
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 2
        rowSpacing: Theme.space.gap
        columnSpacing: Theme.space.gap
        uniformCellWidths: true

        QuickTile {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.panel.tileH
            icon: "wifi"
            title: "Wi-Fi"
            subtitle: !NetworkService.available ? "Unavailable" : !NetworkService.enabled ? "Off" : NetworkService.ssid || "On"
            active: NetworkService.enabled
            enabled: NetworkService.available
            expandable: true
            onClicked: NetworkService.toggle()
            onExpandRequested: root.detail = "wifi"
        }

        QuickTile {
            readonly property var devices: BluetoothService.connected

            Layout.fillWidth: true
            Layout.preferredHeight: Theme.panel.tileH
            icon: "bluetooth"
            title: "Bluetooth"
            subtitle: !BluetoothService.available ? "Unavailable" : !BluetoothService.enabled ? "Off" : devices.length ? devices[0].name + (devices.length > 1 ? " +" + (devices.length - 1) : "") : "On"
            active: BluetoothService.enabled
            enabled: BluetoothService.available
            expandable: true
            onClicked: BluetoothService.toggle()
            onExpandRequested: root.detail = "bluetooth"
        }

        QuickTile {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.panel.tileH
            icon: "airplane"
            title: "Airplane mode"
            subtitle: AirplaneService.active ? "On" : "Off"
            active: AirplaneService.active
            enabled: AirplaneService.available
            onClicked: AirplaneService.toggle()
        }

        QuickTile {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.panel.tileH
            icon: "moon"
            title: "Do not disturb"
            subtitle: NotificationService.dnd ? "On" : "Off"
            active: NotificationService.dnd
            onClicked: NotificationService.toggleDnd()
        }

        QuickTile {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.panel.tileH
            icon: AudioService.muted ? "speaker-mute" : "speaker"
            title: "Speaker"
            subtitle: !AudioService.hasSink ? "Unavailable" : AudioService.muted ? "Muted" : "On"
            active: AudioService.hasSink && !AudioService.muted
            enabled: AudioService.hasSink
            expandable: true
            onClicked: AudioService.toggleMute()
            onExpandRequested: root.detail = "output"
        }

        QuickTile {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.panel.tileH
            icon: "mic"
            title: "Microphone"
            subtitle: !AudioService.hasMic ? "Unavailable" : AudioService.micMuted ? "Off" : "On"
            active: AudioService.hasMic && !AudioService.micMuted
            enabled: AudioService.hasMic
            expandable: true
            onClicked: AudioService.toggleMic()
            onExpandRequested: root.detail = "input"
        }

        QuickTile {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.panel.tileH
            icon: "coffee"
            title: "Caffeine"
            subtitle: CaffeineService.enabled ? "On" : "Off"
            active: CaffeineService.enabled
            onClicked: CaffeineService.toggle()
        }

        QuickTile {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.panel.tileH
            icon: "leaf"
            title: "Power saver"
            subtitle: !PowerProfileService.available ? "Unavailable" : PowerProfileService.saver ? "On" : "Off"
            active: PowerProfileService.saver
            enabled: PowerProfileService.available
            onClicked: PowerProfileService.toggle()
        }
    }

    OutlineBox {
        Layout.fillWidth: true
        Layout.preferredHeight: sliders.implicitHeight + 2 * Theme.space.pad

        Column {
            id: sliders
            x: Theme.space.pad
            y: Theme.space.pad
            width: parent.width - 2 * Theme.space.pad
            spacing: Theme.space.sm

            LevelSlider {
                width: parent.width
                icon: AudioService.muted ? "speaker-mute" : "speaker"
                iconInteractive: true
                value: AudioService.volume
                muted: AudioService.muted
                enabled: AudioService.hasSink
                onMoved: v => AudioService.setVolume(v)
                onIconClicked: AudioService.toggleMute()
            }

            LevelSlider {
                width: parent.width
                icon: "sun"
                value: BrightnessService.value
                minimum: 0.01
                enabled: BrightnessService.available
                onMoved: v => BrightnessService.setValue(v)
            }
        }
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 3
        columnSpacing: Theme.space.gap
        uniformCellWidths: true

        SessionButtonWidget {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.panel.tileH
            icon: "power"
            command: ["systemctl", "poweroff"]
        }

        SessionButtonWidget {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.panel.tileH
            icon: "reboot"
            command: ["systemctl", "reboot"]
        }

        SessionButtonWidget {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.panel.tileH
            icon: "logout"
            command: ["niri", "msg", "action", "quit", "--skip-confirmation"]
        }
    }
}
