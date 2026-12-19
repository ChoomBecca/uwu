import QtQuick
import qs.style

NumberAnimation {
    duration: Theme.motion.ms(Theme.motion.normal)
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.motion.ease
}
