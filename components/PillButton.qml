import QtQuick
import qs.style

Rectangle {
    id: root

    property string text
    property bool hoverDanger: false
    readonly property bool warn: hoverDanger && area.containsMouse

    signal clicked

    implicitWidth: label.implicitWidth + 2 * Theme.space.md
    implicitHeight: Theme.control.sm
    radius: height / 2
    color: "transparent"
    border.width: Theme.stroke.width
    border.color: warn ? Theme.colors.danger : area.containsMouse ? Theme.colors.hoverLine : Theme.colors.outline
    opacity: enabled ? 1 : Theme.alpha.disabled
    scale: area.pressed ? Theme.motion.pressScale : 1

    Behavior on scale {
        BounceAnim { duration: Theme.motion.ms(area.pressed ? Theme.motion.fast : Theme.motion.bounce) }
    }

    StyledText {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.warn ? Theme.colors.danger : Theme.colors.text
        font.pixelSize: Theme.fonts.xs
        font.bold: true
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
