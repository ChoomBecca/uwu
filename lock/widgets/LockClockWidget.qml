import QtQuick
import Quickshell
import qs.components
import qs.style

StyledText {
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    text: Qt.formatTime(clock.date, "HH:mm")
    font.pixelSize: Theme.lock.clock
    font.bold: true
    font.features: { "tnum": 1 }
}
