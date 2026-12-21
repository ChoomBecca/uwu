pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var list: []

    function refresh(): void {
        ps.running = true;
    }

    function kill(pid: int): void {
        Quickshell.execDetached(["kill", String(pid)]);
    }

    function name(comm: string, args: string): string {
        if (comm.length < 15)
            return comm;
        const command = args.split(" -")[0].trim();
        return command.slice(command.lastIndexOf("/") + 1) || comm;
    }

    function parse(text: string): var {
        return text.split("\n")
            .filter(l => l.length > 40)
            .map(l => ({
                pid: Number(l.slice(0, 10)),
                rss: Number(l.slice(11, 23)) * 1024,
                name: root.name(l.slice(24, 40).trim(), l.slice(41))
            }));
    }

    Process {
        id: ps
        command: ["ps", "-u", Quickshell.env("USER"), "-o", "pid:10=,rss:12=,comm:16=,args=", "--sort=-rss"]
        environment: ({ LC_ALL: "C" })
        stdout: StdioCollector {
            onStreamFinished: root.list = root.parse(text)
        }
    }
}
