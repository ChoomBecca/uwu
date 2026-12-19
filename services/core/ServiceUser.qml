import QtQuick

QtObject {
    id: root

    required property var service
    property bool active: false
    property bool holding: false

    function sync(): void {
        if (root.active === root.holding)
            return;
        root.holding = root.active;
        if (root.holding)
            root.service.acquire();
        else
            root.service.release();
    }

    onActiveChanged: sync()
    Component.onCompleted: sync()
    Component.onDestruction: {
        if (root.holding)
            root.service.release();
    }
}
