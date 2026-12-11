pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool wifiConnected: false
    property string wifiSsid: ""
    property int wifiSignal: 0
    property string wifiIcon: {
        if (!root.wifiConnected) return "󰤭"
        if (root.wifiSignal <= 20) return "󰤯"
        if (root.wifiSignal <= 40) return "󰤟"
        if (root.wifiSignal <= 60) return "󰤢"
        if (root.wifiSignal <= 80) return "󰤥"
        return "󰤨"
    }
    property string wifiText: root.wifiConnected ? root.wifiIcon + " " + root.wifiSsid : root.wifiIcon

    property bool vpnConnected: false
    property string vpnName: ""
    property string vpnText: root.vpnConnected ? "󰒘 " + root.vpnName : ""

    function refresh() {
        vpnProc.running = true
        wifiProc.running = true
    }

    Timer {
        id: debounceTimer
        interval: 150
        repeat: false
        onTriggered: root.refresh()
    }

    Timer {
        interval: 15000
        running: true
        repeat: true
        onTriggered: wifiProc.running = true
    }

    Process {
        id: nmMonitor
        running: true
        command: ["stdbuf", "-oL", "nmcli", "monitor"]
        stdout: SplitParser {
            onRead: (line) => {
                debounceTimer.restart()
            }
        }
    }

    Process {
        id: vpnProc
        running: true
        command: ["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show", "--active"]
        stdout: StdioCollector {
            onStreamFinished: {
                let foundName = ""
                const lines = this.text.trim().split("\n")
                for (const line of lines) {
                    const sep = line.lastIndexOf(":")
                    if (sep === -1) continue
                    const type = line.slice(sep + 1)
                    if (type === "vpn" || type === "wireguard") {
                        const rawName = line.slice(0, sep).replace(/\\:/g, ":")
                        foundName = rawName.replace(/^ProtonVPN\s+/i, "")
                        break
                    }
                }
                root.vpnConnected = foundName.length > 0
                root.vpnName = foundName
            }
        }
    }

    Process {
        id: wifiProc
        running: true
        command: ["nmcli", "-t", "-f", "ACTIVE,SSID,SIGNAL", "dev", "wifi", "list", "--rescan", "no"]
        stdout: StdioCollector {
            onStreamFinished: {
                let foundSsid = ""
                let foundSignal = 0
                const lines = this.text.trim().split("\n")
                for (const line of lines) {
                    if (!line.startsWith("yes:")) continue
                    const sep = line.lastIndexOf(":")
                    if (sep <= 4) continue
                    foundSignal = parseInt(line.slice(sep + 1)) || 0
                    foundSsid = line.slice(4, sep).replace(/\\:/g, ":")
                    break
                }
                root.wifiConnected = foundSsid.length > 0
                root.wifiSsid = foundSsid
                root.wifiSignal = foundSignal
            }
        }
    }
}
