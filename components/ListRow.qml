import QtQuick
import QtQuick.Layouts
import qs.style

Rectangle {
    id: root

    property string icon
    property string title
    property string subtitle
    property string trailing
    property bool current: false
    property bool secure: false

    signal clicked

    implicitHeight: Theme.panel.rowH
    radius: Theme.radius.inner
    color: "transparent"
    border.width: Theme.stroke.width
    border.color: area.containsMouse ? Theme.colors.hoverLine : "transparent"

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.space.pad
        anchors.rightMargin: Theme.space.pad
        spacing: Theme.space.md

        Icon {
            name: root.icon
            size: Theme.icon.md
            opacity: root.current ? 1 : Theme.alpha.dim
        }

        Column {
            Layout.fillWidth: true

            StyledText {
                width: parent.width
                text: root.title
                elide: Text.ElideRight
                font.pixelSize: Theme.fonts.sm
            }

            StyledText {
                width: parent.width
                visible: text !== ""
                text: root.subtitle
                elide: Text.ElideRight
                color: Theme.colors.textDim
                font.pixelSize: Theme.fonts.xs
            }
        }

        Item {
            implicitWidth: Theme.icon.md
            implicitHeight: Theme.icon.md

            Icon {
                anchors.centerIn: parent
                visible: root.current || root.secure
                name: root.current ? "check" : "lock"
                size: root.current ? Theme.icon.md : Theme.icon.sm
                opacity: root.current ? 1 : Theme.alpha.dim
            }
        }

        StyledText {
            visible: text !== ""
            text: root.trailing
            color: Theme.colors.textDim
            font.pixelSize: Theme.fonts.xs
            font.features: { "tnum": 1 }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
