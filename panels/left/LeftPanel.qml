import QtQuick
import QtQuick.Layouts
import qs.components
import qs.panels.left.widgets
import qs.services
import qs.services.core
import qs.style

Item {
    id: root

    property bool open: false

    ServiceUser {
        service: SystemService
        active: root.open
    }

    ColumnLayout {
        anchors.fill: parent
        visible: SystemService.ready
        spacing: Theme.space.gap

        CpuWidget {
            Layout.fillWidth: true
            Layout.fillHeight: true
        }

        MemoryWidget {
            Layout.fillWidth: true
        }

        ProcessesWidget {
            Layout.fillWidth: true
            visible: SystemService.procs.length > 0
        }

        BatteryWidget {
            Layout.fillWidth: true
            visible: SystemService.battery !== null
        }

        DisksWidget {
            Layout.fillWidth: true
            visible: SystemService.disks.length > 0
        }

        NetworkWidget {
            Layout.fillWidth: true
            Layout.fillHeight: true
        }

        UpdatesWidget {
            Layout.fillWidth: true
        }
    }

    StyledText {
        anchors.centerIn: parent
        visible: !SystemService.ready
        text: "Reading system stats…"
        color: Theme.colors.textDim
        font.pixelSize: Theme.fonts.sm
    }
}
