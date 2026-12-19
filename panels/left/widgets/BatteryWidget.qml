import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.style

Section {
    id: root

    readonly property var battery: SystemService.battery ?? ({})

    function status(): string {
        const b = root.battery;
        const time = b.mins !== null && b.mins !== undefined ? SystemService.duration(b.mins * 60) : "";
        if (b.status === "Charging")
            return time ? time + " to full" : "Charging";
        if (b.status === "Discharging")
            return time ? time + " left" : "Discharging";
        return b.status ?? "";
    }

    Metric {
        Layout.fillWidth: true
        label: "Battery"
        value: (root.battery.cap ?? 0) + "%"
        detail: root.status()
        ratio: (root.battery.cap ?? 0) / 100
        danger: ratio < Theme.panel.low
    }

    Flow {
        Layout.fillWidth: true
        visible: facts.count > 0
        spacing: Theme.space.md

        Repeater {
            id: facts

            model: {
                const b = root.battery;
                const list = [];
                if (b.health !== null && b.health !== undefined)
                    list.push("Health " + b.health + "%");
                if (b.cycles)
                    list.push(b.cycles + " cycles");
                if (b.watts)
                    list.push((b.watts / 10).toFixed(1) + " W");
                return list;
            }

            StyledText {
                required property string modelData

                text: modelData
                color: Theme.colors.textDim
                font.pixelSize: Theme.fonts.xs
            }
        }
    }
}
