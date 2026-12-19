import QtQuick
import QtQuick.Layouts
import qs.style

RowLayout {
    id: root

    property date date

    readonly property var days: {
        const monday = new Date(date.getFullYear(), date.getMonth(), date.getDate() - (date.getDay() + 6) % 7);
        return Array.from({ length: 7 }, (_, i) => new Date(monday.getFullYear(), monday.getMonth(), monday.getDate() + i));
    }

    readonly property real leftInset: cells.count > 0 && cells.itemAt(0) ? cells.itemAt(0).inset : 0
    readonly property real rightInset: cells.count > 0 && cells.itemAt(cells.count - 1) ? cells.itemAt(cells.count - 1).inset : 0

    spacing: Theme.space.sm

    Repeater {
        id: cells

        model: root.days

        Item {
            id: day

            required property date modelData
            readonly property bool today: modelData.getDate() === root.date.getDate() && modelData.getMonth() === root.date.getMonth()
            readonly property real inset: (width - label.width) / 2

            Layout.fillWidth: true
            Layout.fillHeight: true

            Column {
                id: label
                anchors.centerIn: parent
                spacing: Theme.space.xs

                Caption {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatDate(day.modelData, "ddd")
                    color: day.today ? Theme.colors.text : Theme.colors.textDim
                }

                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: day.modelData.getDate()
                    color: day.today ? Theme.colors.text : Theme.colors.textDim
                    font.pixelSize: Theme.fonts.lg
                    font.bold: day.today
                    font.features: { "tnum": 1 }
                }
            }
        }
    }
}
