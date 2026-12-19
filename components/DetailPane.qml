import QtQuick
import QtQuick.Layouts
import qs.style

OutlineBox {
    id: root

    property string title
    property string status
    property string action
    property bool actionEnabled: true
    default property alias content: body.data

    signal back
    signal actionTriggered

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.space.pad
        spacing: Theme.space.sm

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.space.sm

            IconButton {
                icon: "chevron-left"
                onClicked: root.back()
            }

            StyledText {
                Layout.fillWidth: true
                text: root.title
                font.pixelSize: Theme.fonts.lg
                font.bold: true
            }

            StyledText {
                visible: text !== ""
                text: root.status
                color: Theme.colors.textDim
                font.pixelSize: Theme.fonts.xs
            }

            IconButton {
                visible: root.action !== ""
                enabled: root.actionEnabled
                icon: root.action
                onClicked: root.actionTriggered()
            }
        }

        Item {
            id: body
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }
}
