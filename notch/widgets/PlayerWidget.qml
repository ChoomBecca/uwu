import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.style

Item {
    id: root

    function time(s: real): string {
        const total = Math.max(0, Math.floor(s));
        const h = Math.floor(total / 3600);
        const m = Math.floor(total % 3600 / 60);
        const sec = String(total % 60).padStart(2, "0");
        return h > 0 ? h + ":" + String(m).padStart(2, "0") + ":" + sec : m + ":" + sec;
    }

    Item {
        anchors.fill: parent
        visible: MprisService.hasPlayer

        Cover {
            id: cover
            width: root.height
            height: width
            radius: Theme.radius.box
            iconSize: Theme.icon.xl
            source: MprisService.artUrl
        }

        ColumnLayout {
            anchors {
                left: cover.right
                leftMargin: Theme.space.gap
                right: parent.right
                top: cover.top
                bottom: cover.bottom
            }
            spacing: 0

            Column {
                Layout.fillWidth: true

                StyledText {
                    width: parent.width
                    text: MprisService.title
                    elide: Text.ElideRight
                    font.pixelSize: Theme.fonts.xl
                    font.bold: true
                }

                StyledText {
                    width: parent.width
                    visible: text !== ""
                    text: MprisService.artist
                    color: Theme.colors.textDim
                    elide: Text.ElideRight
                    font.pixelSize: Theme.fonts.sm
                }

                StyledText {
                    width: parent.width
                    visible: text !== ""
                    text: MprisService.album
                    color: Theme.colors.textDim
                    elide: Text.ElideRight
                    font.pixelSize: Theme.fonts.xs
                }
            }

            Item {
                Layout.fillHeight: true
                Layout.minimumHeight: Theme.space.pad
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.bottomMargin: Theme.space.sm
                visible: MprisService.length > 0
                spacing: Theme.space.sm

                StyledText {
                    text: root.time(progress.shown * MprisService.length)
                    color: Theme.colors.textDim
                    font.pixelSize: Theme.fonts.xs
                    font.features: { "tnum": 1 }
                }

                SegmentSlider {
                    id: progress
                    Layout.fillWidth: true
                    enabled: MprisService.canSeek
                    value: MprisService.length > 0 ? MprisService.position / MprisService.length : 0
                    onCommitted: v => MprisService.seek(v)
                }

                StyledText {
                    text: root.time(MprisService.length)
                    color: Theme.colors.textDim
                    font.pixelSize: Theme.fonts.xs
                    font.features: { "tnum": 1 }
                }
            }

            Row {
                Layout.alignment: Qt.AlignHCenter
                spacing: Theme.space.xs

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: Theme.control.lg
                    icon: "media-shuffle"
                    checkable: true
                    checked: MprisService.shuffle
                    enabled: MprisService.shuffleSupported
                    onClicked: MprisService.toggleShuffle()
                }

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: Theme.control.lg
                    icon: "media-prev"
                    iconSize: Theme.icon.lg
                    enabled: MprisService.canPrev
                    onClicked: MprisService.prev()
                }

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: Theme.control.xl
                    icon: MprisService.isPlaying ? "media-pause" : "media-play"
                    iconSize: Theme.icon.xl
                    enabled: MprisService.canToggle
                    onClicked: MprisService.toggle()
                }

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: Theme.control.lg
                    icon: "media-next"
                    iconSize: Theme.icon.lg
                    enabled: MprisService.canNext
                    onClicked: MprisService.next()
                }

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: Theme.control.lg
                    icon: "media-repeat"
                    checkable: true
                    checked: MprisService.looping
                    enabled: MprisService.loopSupported
                    onClicked: MprisService.toggleLoop()
                }
            }
        }
    }

    Column {
        anchors.centerIn: parent
        visible: !MprisService.hasPlayer
        spacing: Theme.space.md

        Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            name: "media-music"
            size: Theme.icon.xl
            opacity: Theme.alpha.disabled
        }

        StyledText {
            text: "Nothing playing"
            color: Theme.colors.textDim
        }
    }
}
