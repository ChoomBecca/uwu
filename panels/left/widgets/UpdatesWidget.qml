import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

Section {
    Metric {
        Layout.fillWidth: true
        label: "Updates"
        value: {
            if (UpdateService.status === "missing")
                return "Install pacman-contrib";
            if (UpdateService.status === "error")
                return "Couldn't check";
            if (UpdateService.status === "checking")
                return "Checking…";
            return UpdateService.count > 0 ? UpdateService.count + " available" : "Up to date";
        }
        detail: UpdateService.status === "ok" ? Qt.formatTime(UpdateService.checkedAt, "HH:mm") : ""
    }
}
