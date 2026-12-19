import QtQuick
import qs.style

NumberAnimation {
    duration: Theme.motion.ms(Theme.motion.bounce)
    easing.type: Easing.OutBack
    easing.overshoot: Theme.motion.overshoot
}
