pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int currentValue: 0
    property int maxValue: 800
    readonly property int percent: maxValue > 0 ? Math.round(currentValue * 100 / maxValue) : 0
    property int pendingSteps: 0
    property int pendingPercent: -1
    property bool pendingGet: false

    function step(steps) {
        pendingPercent = -1;
        pendingSteps += steps;
        flush();
    }

    function setPercent(pct) {
        const clamped = Math.max(1, Math.min(100, Math.round(pct)));
        pendingSteps = 0;
        pendingPercent = clamped;
        currentValue = Math.round(clamped * maxValue / 100);
        flush();
    }

    function requestGet() {
        if (getProc.running) {
            pendingGet = true;
            return;
        }
        getProc.running = true;
    }

    function flush() {
        if (setProc.running)
            return;
        if (pendingPercent >= 0) {
            const pct = pendingPercent;
            pendingPercent = -1;
            setProc.command = ["brightnessctl", "set", pct + "%"];
            setProc.running = true;
            return;
        }
        if (pendingSteps !== 0) {
            const n = pendingSteps;
            pendingSteps = 0;
            const minRaw = Math.max(1, Math.round(maxValue / 100));
            const cmd = ["brightnessctl"];
            if (n < 0)
                cmd.push("-n" + minRaw);
            cmd.push("set", Math.abs(n) + "%" + (n > 0 ? "+" : "-"));
            setProc.command = cmd;
            setProc.running = true;
        }
    }

    Timer {
        id: monitorRestartTimer
        interval: 1500
        repeat: false
        onTriggered: {
            backlightMonitor.running = true;
            root.requestGet();
        }
    }

    Process {
        id: backlightMonitor
        running: true
        command: ["stdbuf", "-oL", "udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("change") && !setProc.running && root.pendingPercent < 0 && root.pendingSteps === 0)
                    root.requestGet();
            }
        }
        onExited: monitorRestartTimer.restart()
    }

    Process {
        id: setProc
        onExited: {
            if (root.pendingPercent >= 0 || root.pendingSteps !== 0)
                root.flush();
            else
                root.requestGet();
        }
    }

    Process {
        id: maxProc
        running: true
        command: ["brightnessctl", "max"]
        stdout: StdioCollector {
            onStreamFinished: {
                const value = parseInt(this.text.trim());
                if (!isNaN(value) && value > 0)
                    root.maxValue = value;
                root.requestGet();
            }
        }
    }

    Process {
        id: getProc
        command: ["brightnessctl", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (setProc.running || root.pendingPercent >= 0 || root.pendingSteps !== 0)
                    return;
                const value = parseInt(this.text.trim());
                if (!isNaN(value))
                    root.currentValue = value;
            }
        }
        onExited: {
            if (root.pendingGet) {
                root.pendingGet = false;
                root.requestGet();
            }
        }
    }
}
