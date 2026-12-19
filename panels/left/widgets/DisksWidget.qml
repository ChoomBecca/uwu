import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.style

Section {
    Repeater {
        model: SystemService.disks

        Metric {
            required property var modelData

            Layout.fillWidth: true
            caps: false
            label: modelData.mount
            value: SystemService.bytes(modelData.used, 0) + " / " + SystemService.bytes(modelData.size, 0)
            ratio: modelData.size > 0 ? modelData.used / modelData.size : 0
            danger: ratio > Theme.panel.hot
        }
    }
}
