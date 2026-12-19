import QtQuick
import qs.components
import qs.services
import qs.style

Item {
    id: root

    implicitWidth: Theme.notch.peekW
    implicitHeight: Theme.notch.peekH

    Cover {
        id: cover
        x: Theme.space.pad
        y: Theme.space.pad
        width: root.height - 2 * Theme.space.pad
        height: width
        radius: Theme.radius.inset(Theme.notch.peekR, Theme.space.pad)
        source: MprisService.artUrl
    }

    Column {
        anchors {
            left: cover.right
            leftMargin: Theme.space.md
            right: controls.left
            rightMargin: Theme.space.sm
            verticalCenter: parent.verticalCenter
        }

        StyledText {
            width: parent.width
            text: MprisService.title
            elide: Text.ElideRight
            font.pixelSize: Theme.fonts.sm
            font.bold: true
        }

        StyledText {
            width: parent.width
            visible: text !== ""
            text: MprisService.artist
            elide: Text.ElideRight
            color: Theme.colors.textDim
            font.pixelSize: Theme.fonts.xs
        }
    }

    Row {
        id: controls
        x: root.width - Theme.space.pad - width
        y: Math.round((root.height - height) / 2)

        IconButton {
            icon: "media-prev"
            iconSize: Theme.icon.sm
            enabled: MprisService.canPrev
            onClicked: MprisService.prev()
        }

        IconButton {
            icon: MprisService.isPlaying ? "media-pause" : "media-play"
            iconSize: Theme.icon.lg
            enabled: MprisService.canToggle
            onClicked: MprisService.toggle()
        }

        IconButton {
            icon: "media-next"
            iconSize: Theme.icon.sm
            enabled: MprisService.canNext
            onClicked: MprisService.next()
        }
    }
}
