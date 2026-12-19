import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.style

Section {
    Metric {
        Layout.fillWidth: true
        label: "CPU"
        value: Math.round(SystemService.cpu * 100) + "%"
        detail: SystemService.cpuTemp !== null ? SystemService.cpuTemp + "°C" : ""
    }

    HistoryGraph {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: Theme.panel.graphH
        values: SystemService.cpuHistory
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.space.sm

        Metric {
            Layout.fillWidth: true
            label: "Cores"
            value: SystemService.cores.length
        }

        SegmentGrid {
            Layout.fillWidth: true
            values: SystemService.cores
        }
    }

    Metric {
        Layout.fillWidth: true
        visible: SystemService.gpu !== null
        label: "GPU"
        value: Math.round((SystemService.gpu ?? 0) * 100) + "%"
        detail: SystemService.gpuTemp !== null ? SystemService.gpuTemp + "°C" : ""
        ratio: SystemService.gpu ?? 0
        danger: ratio > Theme.panel.hot
    }
}
