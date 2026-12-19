import QtQuick
import qs.style

Item {
    id: root

    property string icon
    property bool iconInteractive: false
    property real value: 0
    property real minimum: 0
    property bool muted: false

    signal moved(real value)
    signal iconClicked

    implicitHeight: Theme.control.md

    IconButton {
        id: button
        anchors.verticalCenter: parent.verticalCenter
        icon: root.icon
        iconSize: Theme.icon.md
        interactive: root.iconInteractive
        onClicked: root.iconClicked()
    }

    SegmentSlider {
        id: slider
        anchors {
            left: button.right
            leftMargin: Theme.space.sm
            right: percent.left
            rightMargin: Theme.space.sm
            verticalCenter: parent.verticalCenter
        }
        value: root.value
        minimum: root.minimum
        fill: root.muted ? Theme.colors.textDim : Theme.colors.text
        onMoved: v => root.moved(v)
    }

    StyledText {
        id: percent
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.control.xl
        horizontalAlignment: Text.AlignRight
        text: Math.round(Math.min(1, slider.shown) * 100) + "%"
        color: root.muted || !root.enabled ? Theme.colors.textDim : Theme.colors.text
        font.pixelSize: Theme.fonts.sm
        font.bold: true
        font.features: { "tnum": 1 }
    }
}
