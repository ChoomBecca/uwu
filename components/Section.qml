import QtQuick
import QtQuick.Layouts
import qs.style

OutlineBox {
    default property alias content: column.data

    implicitHeight: column.implicitHeight + 2 * Theme.space.pad

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: Theme.space.pad
        spacing: Theme.space.gap
    }
}
