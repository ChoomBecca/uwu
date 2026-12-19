pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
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

    function show(entry: var): void {
        if (root.blocked)
            return;
        root.current = entry;
        root.screen = NiriService.focusedOutput;
        root.showing = true;
        osdTimer.restart();
    }

    function level(source: string): void {
        root.show({ kind: "level", source: source });
    }

    function toggle(icon: string, label: string, on: bool): void {
        root.show({ kind: "toggle", icon: icon, label: label, on: on });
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
}
