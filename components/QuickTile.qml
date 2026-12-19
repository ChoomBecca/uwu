import QtQuick
import QtQuick.Layouts
import qs.style

Tile {
    id: root

    property string icon
    property string title
    property string subtitle
    property color swatch: "transparent"
    property bool expandable: false

    signal expandRequested

    RowLayout {
        anchors {
            fill: parent
            leftMargin: Theme.space.pad
            rightMargin: Theme.space.pad
        }
        spacing: Theme.space.md

        Icon {
            name: root.icon
            size: Theme.icon.md
            opacity: root.active ? 1 : Theme.alpha.dim
        }

        Column {
            Layout.fillWidth: true

            StyledText {
                width: parent.width
                text: root.title
                elide: Text.ElideRight
                font.pixelSize: Theme.fonts.sm
                font.bold: true
            }

            Row {
                width: parent.width
                spacing: Theme.space.xs

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.swatch.a > 0
                    width: Theme.icon.sm
                    height: width
                    radius: Theme.segment.radius
                    color: root.swatch
                }

                StyledText {
                    width: parent.width - (root.swatch.a > 0 ? Theme.icon.sm + parent.spacing : 0)
                    text: root.subtitle
                    elide: Text.ElideRight
                    color: Theme.colors.textDim
                    font.pixelSize: Theme.fonts.xs
                    font.features: { "tnum": 1 }
                }
            }
        }

        Item {
            visible: root.expandable
            Layout.fillHeight: true
            Layout.preferredWidth: Theme.icon.md

            Icon {
                anchors.centerIn: parent
                name: "chevron-right"
                size: Theme.icon.md
                opacity: chevron.containsMouse ? 1 : Theme.alpha.dim
            }

            MouseArea {
                id: chevron
                anchors.fill: parent
                anchors.leftMargin: -Theme.space.sm
                anchors.rightMargin: -Theme.space.pad
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.expandRequested()
            }
        }
    }
}
