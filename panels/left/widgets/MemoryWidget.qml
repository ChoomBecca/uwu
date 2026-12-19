import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.style

Section {
    Metric {
        Layout.fillWidth: true
        label: "Memory"
        value: SystemService.bytes(SystemService.memUsed, 1) + " / " + SystemService.bytes(SystemService.memTotal, 0)
        ratio: SystemService.memTotal > 0 ? SystemService.memUsed / SystemService.memTotal : 0
        danger: ratio > Theme.panel.hot
    }

    Metric {
        Layout.fillWidth: true
        visible: SystemService.swapTotal > 0
        label: "Swap"
        value: SystemService.bytes(SystemService.swapUsed, 1) + " / " + SystemService.bytes(SystemService.swapTotal, 0)
        ratio: SystemService.swapTotal > 0 ? SystemService.swapUsed / SystemService.swapTotal : 0
        danger: ratio > Theme.panel.hot
    }
}
