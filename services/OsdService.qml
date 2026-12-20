pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import Quickshell.Services.UPower
import qs.style

Singleton {
    id: root

    property var current: null
    property bool showing: false
    property Notification toast: null
    property bool toastShowing: false
    property string screen: ""
    property bool ready: false
    readonly property bool blocked: !ready || PanelService.rightOpen
    readonly property int readyDelay: 3000
    readonly property real battery: UPower.displayDevice?.percentage ?? 1
    property int batteryWarned: 0

    function checkBattery(): void {
        if (!UPower.onBattery) {
            root.batteryWarned = 0;
            return;
        }
        if (root.blocked)
            return;
        if (root.battery <= Theme.panel.critical && root.batteryWarned < 3) {
            root.batteryWarned = 3;
            root.warnBattery("critical", root.battery);
        } else if (root.battery <= Theme.panel.low && root.batteryWarned < 2) {
            root.batteryWarned = 2;
            root.warnBattery("low", root.battery);
        } else if (root.battery <= Theme.panel.warn && root.batteryWarned < 1) {
            root.batteryWarned = 1;
            root.warnBattery("warn", root.battery);
        }
    }

    function warnBattery(level: string, left: real): void {
        const labels = {
            warn: "Battery low",
            low: "Battery very low",
            critical: "Battery critical"
        };
        if (labels[level])
            root.status("battery-low", labels[level], Math.round(left * 100) + "%", level !== "warn");
    }

    onBatteryChanged: checkBattery()
    onReadyChanged: checkBattery()

    Connections {
        target: UPower

        function onOnBatteryChanged(): void {
            root.checkBattery();
        }
    }

    function show(entry: var): void {
        if (root.blocked)
            return;
        root.current = entry;
        root.screen = NiriService.focusedOutput;
        root.showing = true;
        osdTimer.restart();
    }

    function level(source: string): void {
        root.show({
            kind: "level",
            source: source
        });
    }

    function status(icon: string, label: string, detail: string, danger: bool): void {
        root.show({
            kind: "status",
            icon: icon,
            label: label,
            detail: detail,
            danger: danger
        });
    }

    function toggle(icon: string, label: string, on: bool): void {
        root.show({
            kind: "status",
            icon: icon,
            label: label,
            detail: on ? "On" : "Off",
            dim: !on
        });
    }

    function radio(icon: string, label: string, on: bool): void {
        if (!radioGuard.running)
            root.toggle(icon, label, on);
    }

    function notify(n: Notification): void {
        if (root.blocked || (NotificationService.dnd && n.urgency !== NotificationUrgency.Critical))
            return;
        root.toast = n;
        root.screen = NiriService.focusedOutput;
        root.toastShowing = true;
        toastTimer.restart();
    }

    function holdToast(hold: bool): void {
        if (!root.toastShowing)
            return;
        if (hold)
            toastTimer.stop();
        else
            toastTimer.restart();
    }

    function invokeToast(action: NotificationAction): void {
        action.invoke();
        root.toastShowing = false;
    }

    function activateToast(): void {
        NotificationService.activate(root.toast);
        root.toastShowing = false;
    }

    Timer {
        interval: root.readyDelay
        running: true
        onTriggered: root.ready = true
    }

    Timer {
        id: osdTimer
        interval: Theme.notch.osdTimeout
        onTriggered: root.showing = false
    }

    Timer {
        id: toastTimer
        interval: Theme.notch.toastTimeout
        onTriggered: root.toastShowing = false
    }

    Timer {
        id: radioGuard
        interval: Theme.notch.osdTimeout
    }

    Connections {
        target: AudioService

        function onVolumeChanged() {
            root.level("volume");
        }

        function onMutedChanged() {
            root.level("volume");
        }

        function onMicMutedChanged() {
            root.toggle("mic", "Microphone", !AudioService.micMuted);
        }
    }

    Connections {
        target: BrightnessService

        function onValueChanged() {
            root.level("brightness");
        }
    }

    Connections {
        target: AirplaneService

        function onActiveChanged() {
            radioGuard.restart();
            root.toggle("airplane", "Airplane mode", AirplaneService.active);
        }
    }

    Connections {
        target: NetworkService

        function onEnabledChanged() {
            root.radio("wifi", "Wi-Fi", NetworkService.enabled);
        }
    }

    Connections {
        target: BluetoothService

        function onEnabledChanged() {
            root.radio("bluetooth", "Bluetooth", BluetoothService.enabled);
        }
    }

    Connections {
        target: NotificationService

        function onDndChanged() {
            root.toggle("moon", "Do not disturb", NotificationService.dnd);
        }

        function onNotified(notification) {
            root.notify(notification);
        }
    }

    Connections {
        target: CaffeineService

        function onEnabledChanged() {
            root.toggle("coffee", "Caffeine", CaffeineService.enabled);
        }
    }

    Connections {
        target: PowerProfileService

        function onSaverChanged() {
            root.toggle("leaf", "Power saver", PowerProfileService.saver);
        }
    }

    IpcHandler {
        target: "osd"

        function battery(level: string): void {
            root.warnBattery(level, Theme.panel[level] ?? 0);
        }
    }
}
