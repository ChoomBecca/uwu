import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root

    property bool active: false
    signal pressed

    anchors {
        left: true
        top: true
        right: root.active
        bottom: root.active
    }
    implicitWidth: 1
    implicitHeight: 1
    color: "transparent"

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "costasiella-catcher"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    mask: Region {
        width: root.active ? root.width : 0
        height: root.active ? root.height : 0
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.active
        acceptedButtons: Qt.AllButtons
        onPressed: root.pressed()
    }
}
