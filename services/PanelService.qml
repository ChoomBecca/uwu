pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool leftOpen: false
    property bool rightOpen: false
    property string screenName: ""

    function isOpen(side: string, name: string): bool {
        return (side === "left" ? root.leftOpen : root.rightOpen) && root.screenName === name;
    }

    function setOpen(side: string, value: bool): void {
        if (side === "left")
            root.leftOpen = value;
        else
            root.rightOpen = value;
    }

    function toggle(side: string, name: string): void {
        const next = !root.isOpen(side, name);
        if (name !== root.screenName)
            root.closeAll();
        root.screenName = name;
        root.setOpen(side, next);
    }

    function closeAll(): void {
        root.leftOpen = false;
        root.rightOpen = false;
    }

    Connections {
        target: NotificationService

        function onActivated() {
            root.closeAll();
        }
    }

    IpcHandler {
        target: "panels"

        function toggleLeft(): void {
            root.toggle("left", NiriService.focusedOutput);
        }

        function toggleRight(): void {
            root.toggle("right", NiriService.focusedOutput);
        }

        function closeAll(): void {
            root.closeAll();
        }
    }
}
