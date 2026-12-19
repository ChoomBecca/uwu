pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Wayland

Singleton {
    id: root

    readonly property bool enabled: StateService.caffeine

    function toggle(): void {
        StateService.caffeine = !StateService.caffeine;
    }

    IdleInhibitor {
        enabled: root.enabled
        window: PanelWindow {
            visible: root.enabled
            implicitWidth: 1
            implicitHeight: 1
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            mask: Region {}
        }
    }
}
