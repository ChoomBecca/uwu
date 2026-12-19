import QtQuick
import QtQuick.Layouts
import qs.style

RowLayout {
    id: root

    property list<string> labels
    property int current: 0

    spacing: Theme.space.sm

    Repeater {
        model: root.labels

        Rectangle {
            id: tab

            required property string modelData
            required property int index
            readonly property bool selected: index === root.current

            Layout.fillWidth: true
            Layout.preferredHeight: Theme.control.md
            radius: height / 2
            color: "transparent"
            border.width: Theme.stroke.width
            border.color: selected ? Theme.colors.hoverLine : area.containsMouse ? Theme.colors.outline : "transparent"

            Behavior on border.color {
                ColorAnimation { duration: Theme.motion.ms(Theme.motion.fast) }
            }

            StyledText {
                anchors.centerIn: parent
                text: tab.modelData
                color: tab.selected ? Theme.colors.text : Theme.colors.textDim
                font.pixelSize: Theme.fonts.sm
                font.bold: true
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.current = tab.index
            }
        }
    }
}
