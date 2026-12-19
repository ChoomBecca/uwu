import QtQuick
import qs.style

Rectangle {
    id: root

    property string icon
    property int iconSize: Theme.icon.md
    property bool interactive: true
    property bool checkable: false
    property bool checked: false
    signal clicked

    implicitWidth: Theme.control.md
    implicitHeight: implicitWidth
    radius: width / 2
    color: "transparent"
    border.width: Theme.stroke.width
    border.color: area.containsMouse ? Theme.colors.hoverLine : "transparent"
    opacity: enabled ? 1 : Theme.alpha.disabled
    scale: area.pressed ? Theme.motion.pressScale : 1

    Behavior on scale {
        BounceAnim { duration: Theme.motion.ms(area.pressed ? Theme.motion.fast : Theme.motion.bounce) }
    }

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        opacity: root.checkable && !root.checked ? Theme.alpha.dim : 1
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.space.xs
        visible: root.checked
        width: Theme.segment.width
        height: width
        radius: width / 2
        color: Theme.colors.text
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
