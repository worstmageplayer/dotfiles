pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool connected: false
    property string name: ""
    property string connectionName: ""
    property string protocol: ""
    property bool busy: false

    function refresh() {
        statusProc.running = true;
    }

    function disconnect() {
        if (!connected || !connectionName || busy)
            return;
        busy = true;
        downProc.command = ["nmcli", "connection", "down", connectionName];
        downProc.running = true;
    }

    function openApp() {
        Quickshell.execDetached([
            "sh", "-c",
            "pgrep -f protonvpn-app >/dev/null || nohup protonvpn-app >/dev/null 2>&1 & hyprctl monitors -j | grep -q '\"special:magic\"' || hyprctl dispatch 'hl.dsp.workspace.toggle_special(\"magic\")'"
        ]);
    }

    Timer {
        id: debounceTimer
        interval: 150
        repeat: false
        onTriggered: root.refresh()
    }

    Process {
        id: nmMonitor
        running: true
        command: ["stdbuf", "-oL", "nmcli", "monitor"]
        stdout: SplitParser {
            onRead: () => debounceTimer.restart()
        }
    }

    Process {
        id: statusProc
        running: true
        command: ["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show", "--active"]
        stdout: StdioCollector {
            onStreamFinished: {
                let raw = "";
                let cleanName = "";
                let proto = "";
                const lines = this.text.trim().split("\n");
                for (const line of lines) {
                    const sep = line.lastIndexOf(":");
                    if (sep === -1)
                        continue;
                    const type = line.slice(sep + 1);
                    if (type === "vpn" || type === "wireguard") {
                        raw = line.slice(0, sep).replace(/\\:/g, ":");
                        cleanName = raw.replace(/^ProtonVPN\s+/i, "");
                        proto = type === "wireguard" ? "WireGuard" : "OpenVPN";
                        break;
                    }
                }
                root.connected = cleanName.length > 0;
                root.connectionName = raw;
                root.name = cleanName;
                root.protocol = proto;
                root.busy = false;
            }
        }
    }

    Process {
        id: downProc
        onExited: root.refresh()
    }
}
