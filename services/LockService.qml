pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs.style

Singleton {
    id: root

    property bool locked: false
    property bool busy: false
    property bool failed: false
    property var wallpapers: ({})
    property string password: ""
    property bool suspending: false
    property bool released: false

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

    onLockedChanged: {
        if (root.locked && root.suspending)
            release.restart();
    }

    IdleMonitor {
        id: idle
        timeout: Theme.lock.idleSec
        onIsIdleChanged: {
            if (idle.isIdle)
                root.lock();
        }
    }

    IdleMonitor {
        id: screenOff
        timeout: Theme.lock.screenOffSec
        onIsIdleChanged: {
            if (screenOff.isIdle)
                Quickshell.execDetached(["niri", "msg", "action", "power-off-monitors"]);
        }
    }

    Process {
        running: !root.released
        command: ["setpriv", "--pdeathsig", "TERM", "systemd-inhibit", "--what=sleep", "--mode=delay", "--who=costasiella", "--why=Lock the screen", "sleep", "infinity"]
    }

    Process {
        running: true
        command: ["setpriv", "--pdeathsig", "TERM", "gdbus", "monitor", "--system", "--dest", "org.freedesktop.login1", "--object-path", "/org/freedesktop/login1"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("PrepareForSleep (true")) {
                    root.suspending = true;
                    if (root.locked)
                        release.restart();
                    else
                        root.lock();
                } else if (line.includes("PrepareForSleep (false")) {
                    root.suspending = false;
                    root.released = false;
                }
            }
        }
    }

    Timer {
        id: release
        interval: Theme.lock.sleepDelay
        onTriggered: root.released = true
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
