import QtQuick
import qs.services
import qs.services.core
import qs.style

Item {
    id: root

    property bool active: false

    implicitWidth: CavaService.bars * Theme.eq.barW + (CavaService.bars - 1) * Theme.eq.gap
    implicitHeight: Theme.eq.minH + CavaService.steps

    ServiceUser {
        service: CavaService
        active: root.active
    }

    Repeater {
        model: CavaService.bars

        Rectangle {
            required property int index

            x: index * (Theme.eq.barW + Theme.eq.gap)
            y: root.height - height
            width: Theme.eq.barW
            height: Theme.eq.minH + (CavaService.levels[index] ?? 0)
            radius: width / 2
            color: Theme.colors.text
        }
    }
}
