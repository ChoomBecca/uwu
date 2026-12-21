pragma Singleton
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string folder: Quickshell.env("HOME") + "/Bilder/Wallpapers"
    property string current: ""

    readonly property FolderListModel model: FolderListModel {
        folder: "file://" + root.folder
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
        showDirs: false
    }

    function indexOf(path: string): int {
        for (let i = 0; i < root.model.count; i++) {
            if (root.model.get(i, "filePath") === path)
                return i;
        }
        return -1;
    }

    function set(path: string): void {
        root.current = path;
        Quickshell.execDetached(["awww", "img", path, "--transition-type", "grow", "--transition-pos", "top", "--transition-fps", "60"]);
    }

    Process {
        running: true
        command: ["awww", "query"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/image: (.+)/);
                if (m)
                    root.current = m[1].trim();
            }
        }
    }
}
