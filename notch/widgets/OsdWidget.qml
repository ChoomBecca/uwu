import QtQuick
import qs.components
import qs.services
import qs.style

Item {
    id: root

    property var entry: null
    readonly property bool volume: entry?.source === "volume"

    implicitWidth: Theme.notch.osdW
    implicitHeight: Theme.notch.peekH

    LevelSlider {
        anchors {
            left: parent.left
            right: parent.right
            margins: Theme.space.pad
            verticalCenter: parent.verticalCenter
        }
        visible: root.entry?.kind === "level"
        icon: root.volume ? (AudioService.muted ? "speaker-mute" : "speaker") : "sun"
        iconInteractive: root.volume
        value: root.volume ? AudioService.volume : BrightnessService.value
        minimum: root.volume ? 0 : 0.01
        muted: root.volume && AudioService.muted
        onMoved: v => root.volume ? AudioService.setVolume(v) : BrightnessService.setValue(v)
        onIconClicked: AudioService.toggleMute()
    }

    Item {
        anchors.fill: parent
        anchors.leftMargin: Theme.space.pad
        anchors.rightMargin: Theme.space.pad
        visible: root.entry?.kind === "status"

        Icon {
            id: icon
            x: Math.round((Theme.control.md - width) / 2)
            anchors.verticalCenter: parent.verticalCenter
            name: root.entry?.icon ?? ""
            size: Theme.icon.lg
        }

        StyledText {
            anchors.left: parent.left
            anchors.leftMargin: Theme.control.md + Theme.space.sm
            anchors.verticalCenter: parent.verticalCenter
            text: root.entry?.label ?? ""
            font.pixelSize: Theme.fonts.sm
            font.bold: true
        }

        StyledText {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: root.entry?.detail ?? ""
            color: root.entry?.danger ? Theme.colors.danger : root.entry?.dim ? Theme.colors.textDim : Theme.colors.text
            font.pixelSize: Theme.fonts.sm
            font.bold: true
        }
    }
}
