pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property var countries: [
        { code: "SG", name: "Singapore" },
        { code: "US", name: "United States" },
        { code: "AU", name: "Australia" },
        { code: "NZ", name: "New Zealand" },
        { code: "MY", name: "Malaysia" }
    ]

    property bool connected: false
    property string name: ""
    property string protocol: ""
    property bool busy: false
    property string action: ""
    property string targetCountry: ""
    property string error: ""
    property bool _refreshPending: false
    property bool _timedOut: false
    property int _lastExitCode: 0
    property string _lastStdout: ""
    property string _lastStderr: ""

    readonly property string activeCountry: {
        if (!connected || !name)
            return "";
        const m = name.match(/^([A-Z]{2})(?:[-#]|$)/);
        return m ? m[1] : "";
    }

    function refresh() {
        if (statusProc.running) {
            _refreshPending = true;
            return;
        }
        statusProc.running = true;
    }

    function clearError() {
        error = "";
        _timedOut = false;
        _lastExitCode = 0;
        _lastStdout = "";
        _lastStderr = "";
    }

    function connectCountry(code) {
        if (!code || busy)
            return;
        busy = true;
        action = "connecting";
        targetCountry = code;
        clearError();
        actionProc.command = ["protonvpn", "connect", "--country", code];
        actionProc.running = true;
        actionWatchdog.restart();
    }

    function disconnect() {
        if (!connected || busy)
            return;
        busy = true;
        action = "disconnecting";
        targetCountry = "";
        clearError();
        actionProc.command = ["protonvpn", "disconnect"];
        actionProc.running = true;
        actionWatchdog.restart();
    }

    function _parseActionError() {
        if (_timedOut)
            return;
        const combined = (_lastStdout + "\n" + _lastStderr).trim();
        if (/desktop app is currently running/i.test(combined)) {
            error = "Close Proton VPN app first";
            return;
        }
        if (/Authentication required/i.test(combined)) {
            error = "Run 'protonvpn signin' in terminal";
            return;
        }
        if (_lastExitCode !== 0 || /^Error:/m.test(combined)) {
            const lines = combined.split("\n").map(l => l.trim()).filter(l => l.length > 0);
            const errLine = lines.find(l => /^Error:/i.test(l)) || lines[0] || "VPN command failed";
            error = errLine.replace(/^Error:\s*/i, "");
        }
    }

    Timer {
        id: debounceTimer
        interval: 150
        repeat: false
        onTriggered: root.refresh()
    }

    Timer {
        id: nmMonitorRestartTimer
        interval: 1500
        repeat: false
        onTriggered: {
            nmMonitor.running = true;
            root.refresh();
        }
    }

    Timer {
        id: actionWatchdog
        interval: 25000
        repeat: false
        onTriggered: {
            if (actionProc.running) {
                root._timedOut = true;
                actionProc.running = false;
                root.busy = false;
                root.action = "";
                root.targetCountry = "";
                root.error = "VPN command timed out";
                root.refresh();
            }
        }
    }

    Process {
        id: nmMonitor
        running: true
        command: ["stdbuf", "-oL", "nmcli", "monitor"]
        stdout: SplitParser {
            onRead: line => {
                if (/(?:connectivity|veth|docker|br-)/i.test(line))
                    return;
                if (/(?:connected|disconnected|using connection|unavailable|tun|wg|proton|vpn)/i.test(line))
                    debounceTimer.restart();
            }
        }
        onExited: nmMonitorRestartTimer.restart()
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
                root.name = cleanName;
                root.protocol = proto;
                if (!actionProc.running) {
                    root.busy = false;
                    root.action = "";
                    root.targetCountry = "";
                }
            }
        }
        onExited: {
            if (root._refreshPending) {
                root._refreshPending = false;
                statusProc.running = true;
            }
        }
    }

    Process {
        id: actionProc
        stdout: StdioCollector {
            onStreamFinished: {
                root._lastStdout = this.text;
                if (!actionProc.running)
                    root._parseActionError();
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                root._lastStderr = this.text;
                if (!actionProc.running)
                    root._parseActionError();
            }
        }
        onExited: exitCode => {
            actionWatchdog.stop();
            root._lastExitCode = exitCode;
            root._parseActionError();
            root.busy = false;
            root.action = "";
            root.targetCountry = "";
            root.refresh();
        }
    }
}
