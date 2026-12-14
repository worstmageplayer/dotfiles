pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int currentValue: 0
    property int maxValue: 800
    readonly property int percent: maxValue > 0 ? Math.round(currentValue * 100 / maxValue) : 0
    property int pendingSteps: 0

    function step(steps) {
        pendingSteps += steps;
        flush();
    }

    function flush() {
        if (setProc.running || pendingSteps === 0)
            return;
        const n = pendingSteps;
        pendingSteps = 0;
        setProc.command = ["brightnessctl", "set", Math.abs(n) + "%" + (n > 0 ? "+" : "-")];
        setProc.running = true;
    }

    Process {
        id: backlightMonitor
        running: true
        command: ["stdbuf", "-oL", "udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("change"))
                    getProc.running = true;
            }
        }
    }

    Process {
        id: setProc
        onExited: {
            getProc.running = true;
            root.flush();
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
                getProc.running = true;
            }
        }
    }

    Process {
        id: getProc
        command: ["brightnessctl", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                const value = parseInt(this.text.trim());
                if (!isNaN(value))
                    root.currentValue = value;
            }
        }
    }
}
