pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam

Singleton {
    id: root

    property bool locked: false
    property bool busy: false
    property bool failed: false
    property var wallpapers: ({})
    property string password: ""

    function lock(): void {
        if (root.locked || wallpaper.running)
            return;
        root.failed = false;
        wallpaper.running = true;
    }

    function unlock(text: string): void {
        if (root.busy || text === "")
            return;
        root.password = text;
        root.failed = false;
        root.busy = true;
        pam.start();
    }

    PamContext {
        id: pam
        configDirectory: Quickshell.shellDir + "/lock/pam"
        config: "password.conf"
        onPamMessage: {
            if (pam.responseRequired)
                pam.respond(root.password);
        }
        onCompleted: result => {
            root.password = "";
            root.busy = false;
            if (result === PamResult.Success)
                root.locked = false;
            else
                root.failed = true;
        }
    }

    Process {
        id: wallpaper
        command: ["sh", "-c", "awww query 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = {};
                for (const line of text.split("\n")) {
                    const m = line.match(/^:?\s*(\S+?):.*image: (.+)$/);
                    if (m)
                        found[m[1]] = m[2].trim();
                }
                root.wallpapers = found;
                root.locked = true;
            }
        }
    }

    IpcHandler {
        target: "lock"

        function lock(): void {
            root.lock();
        }
    }
}
