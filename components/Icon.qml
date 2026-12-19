import QtQuick
import Quickshell
import qs.style

Image {
    property string name
    property int size: Theme.icon.md

    width: size
    height: size
    source: name ? "file://" + Quickshell.shellDir + "/assets/icons/" + name + ".svg" : ""
    sourceSize: Qt.size(size * Screen.devicePixelRatio, size * Screen.devicePixelRatio)
}
