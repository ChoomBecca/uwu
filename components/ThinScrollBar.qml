import QtQuick
import QtQuick.Controls
import qs.style

ScrollBar {
    policy: ScrollBar.AsNeeded
    visible: size < 1
    implicitWidth: Theme.stroke.scrollbar
    background: null

    contentItem: Rectangle {
        implicitWidth: Theme.stroke.scrollbar
        radius: width / 2
        color: Theme.colors.handle
    }
}
