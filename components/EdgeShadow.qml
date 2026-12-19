import QtQuick
import qs.style

Rectangle {
    id: root

    property bool mirrored: false

    function tone(k: real): color {
        return Qt.alpha(Theme.colors.shadow, Theme.shadow.opacity * k);
    }

    width: Theme.shadow.pad
    rotation: mirrored ? 180 : 0

    gradient: Gradient {
        orientation: Gradient.Horizontal

        GradientStop { position: 0; color: root.tone(0.5) }
        GradientStop { position: 0.2; color: root.tone(0.3) }
        GradientStop { position: 0.45; color: root.tone(0.12) }
        GradientStop { position: 0.7; color: root.tone(0.03) }
        GradientStop { position: 1; color: root.tone(0) }
    }
}
