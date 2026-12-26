import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.style

PanelWindow {
    id: root

    required property string side
    signal triggered

    anchors {
        bottom: true
        left: root.side === "left"
        right: root.side === "right"
    }
    implicitWidth: Theme.panel.corner
    implicitHeight: Theme.panel.corner
    color: "transparent"

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "costasiella-corner-" + side
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Timer {
        id: dwell
        interval: Theme.panel.cornerDelay
        onTriggered: root.triggered()
    }

    HoverHandler {
        onHoveredChanged: hovered ? dwell.restart() : dwell.stop()
    }
}
