pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    readonly property bool dnd: StateService.dnd
    readonly property var notifications: server.trackedNotifications
    readonly property int count: notifications.values.length

    signal activated
    signal notified(Notification notification)

    function toggleDnd(): void {
        StateService.dnd = !StateService.dnd;
    }

    function themeIcon(name: string): string {
        return name && Quickshell.hasThemeIcon(name) ? Quickshell.iconPath(name) : "";
    }

    function fileUrl(path: string): string {
        return path.startsWith("file://") ? path : path.startsWith("/") ? "file://" + path : "";
    }

    function iconFor(n: Notification): string {
        if (!n)
            return "";
        if (n.image)
            return n.image.startsWith("image://icon/") ? root.themeIcon(n.image.slice(13)) : n.image;
        return root.fileUrl(n.appIcon) || root.themeIcon(n.appIcon);
    }

    function defaultAction(n: Notification): NotificationAction {
        return n?.actions.find(a => a.identifier === "default") ?? null;
    }

    function extraActions(n: Notification): var {
        return n ? n.actions.filter(a => a.identifier !== "default") : [];
    }

    function activate(n: Notification): void {
        const action = root.defaultAction(n);
        if (!action)
            return;
        action.invoke();
        root.activated();
    }

    function clearAll(): void {
        [...root.notifications.values].forEach(n => n.dismiss());
    }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true
        actionsSupported: true
        persistenceSupported: true
        onNotification: n => {
            n.tracked = true;
            root.notified(n);
        }
    }
}
