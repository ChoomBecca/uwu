pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string target: ""

    function open(target: string, file: bool): void {
        if (query.running)
            return;
        root.target = target;
        query.command = ["sh", "-c", 't="$1"; [ -n "$2" ] && t=$(xdg-mime query filetype "$2"); xdg-mime query default "$t"', "sh", "x-scheme-handler/https", file ? target : ""];
        query.running = true;
    }

    Process {
        id: query
        stdout: StdioCollector {
            onStreamFinished: {
                const id = text.trim().replace(/\.desktop$/, "");
                if (id)
                    NiriService.expect(DesktopEntries.byId(id)?.startupClass || id);
                Quickshell.execDetached(["xdg-open", root.target]);
            }
        }
    }
}
