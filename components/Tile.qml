import QtQuick
import qs.style

OutlineBox {
    id: root

    property bool active: false
    property bool danger: false

    signal clicked

    color: danger ? Theme.colors.dangerFill : active ? Theme.colors.selected : "transparent"
    border.color: danger ? Theme.colors.danger : area.containsMouse ? Theme.colors.hoverLine : Theme.colors.outline
    opacity: enabled ? 1 : Theme.alpha.disabled
    scale: area.pressed ? Theme.motion.pressScale : 1

    Behavior on scale {
        BounceAnim { duration: Theme.motion.ms(area.pressed ? Theme.motion.fast : Theme.motion.bounce) }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
