pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int currentValue: 0
    property int maxValue: 800
    readonly property int percent: maxValue > 0 ? Math.round(currentValue * 100 / maxValue) : 0

    function step(delta) {
        if (delta > 0)
            upProc.running = true;
        else if (delta < 0)
            downProc.running = true;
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
        id: upProc
        command: ["brightnessctl", "set", "1%+"]
        onExited: getProc.running = true
    }

    Process {
        id: downProc
        command: ["brightnessctl", "set", "1%-"]
        onExited: getProc.running = true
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
