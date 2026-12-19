import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.style

Section {
    Metric {
        Layout.fillWidth: true
        label: "Network"
        value: "↓ " + SystemService.rate(SystemService.rx)
        detail: "↑ " + SystemService.rate(SystemService.tx)
    }

    HistoryGraph {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: Theme.panel.graphH
        values: SystemService.rxHistory
        values2: SystemService.txHistory
        maxValue: 0
    }
}
