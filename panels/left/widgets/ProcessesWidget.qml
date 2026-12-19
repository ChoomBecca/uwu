import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.style

Section {
    id: root

    readonly property int cpuW: Theme.control.xl
    readonly property int memW: Theme.control.xl + Theme.space.xl

    Item {
        Layout.fillWidth: true
        implicitHeight: title.implicitHeight

        Caption {
            id: title
            text: "Processes"
        }

        Caption {
            anchors.right: parent.right
            anchors.rightMargin: root.memW
            width: root.cpuW
            horizontalAlignment: Text.AlignRight
            text: "CPU"
        }

        Caption {
            anchors.right: parent.right
            width: root.memW
            horizontalAlignment: Text.AlignRight
            text: "Mem"
        }
    }

    Repeater {
        model: SystemService.procs

        Item {
            id: row

            required property var modelData

            Layout.fillWidth: true
            implicitHeight: name.implicitHeight

            StyledText {
                id: name
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.rightMargin: root.cpuW + root.memW + Theme.space.md
                text: row.modelData.name
                elide: Text.ElideRight
                font.pixelSize: Theme.fonts.sm
            }

            StyledText {
                anchors.right: parent.right
                anchors.rightMargin: root.memW
                width: root.cpuW
                horizontalAlignment: Text.AlignRight
                text: (row.modelData.cpu / 10).toFixed(row.modelData.cpu < 100 ? 1 : 0) + "%"
                color: row.modelData.cpu / 1000 > Theme.panel.hot ? Theme.colors.danger : Theme.colors.text
                font.pixelSize: Theme.fonts.sm
                font.bold: true
                font.features: { "tnum": 1 }
            }

            StyledText {
                anchors.right: parent.right
                width: root.memW
                horizontalAlignment: Text.AlignRight
                text: SystemService.bytes(row.modelData.rss * 1024, 0)
                color: Theme.colors.textDim
                font.pixelSize: Theme.fonts.sm
                font.features: { "tnum": 1 }
            }
        }
    }
}
