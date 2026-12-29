pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking

Singleton {
    id: root

    readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) || null
    readonly property bool enabled: Networking.wifiEnabled
    readonly property var activeNetwork: {
        if (!device || !enabled)
            return null;
        return device.networks.values.find(n => n.connected) || null;
    }
    readonly property bool connected: activeNetwork !== null
    readonly property string ssid: activeNetwork ? activeNetwork.name : ""
    readonly property int signal: activeNetwork ? Math.round(activeNetwork.signalStrength * 100) : 0

    readonly property var networks: {
        if (!device || !enabled)
            return [];
        const list = device.networks.values.filter(n => n && n.name && n.name.length > 0);
        list.sort((a, b) => {
            if (a.connected !== b.connected)
                return a.connected ? -1 : 1;
            if (a.known !== b.known)
                return a.known ? -1 : 1;
            return b.signalStrength - a.signalStrength;
        });
        return list.slice(0, 10);
    }

    property string band: ""
    property string ip: ""
    property bool _detailPending: false
    property bool _dhcpRetried: false

    readonly property string detail: {
        if (band && ip)
            return band + " · " + ip;
        if (band)
            return band;
        if (ip)
            return ip;
        return "";
    }

    Component.onCompleted: {
        if (connected)
            refreshDetail();
    }

    onConnectedChanged: {
        dhcpRetryTimer.stop();
        _dhcpRetried = false;
        band = "";
        ip = "";
        if (connected)
            refreshDetail();
    }

    onSsidChanged: {
        dhcpRetryTimer.stop();
        _dhcpRetried = false;
        band = "";
        ip = "";
        if (connected)
            refreshDetail();
    }

    function toggle() {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }

    function setScanning(active) {
        if (device)
            device.scannerEnabled = active;
    }

    function refreshDetail() {
        if (!connected || !device) {
            band = "";
            ip = "";
            _detailPending = false;
            return;
        }
        if (detailProc.running) {
            _detailPending = true;
            return;
        }
        detailProc.running = true;
    }

    Timer {
        id: dhcpRetryTimer
        interval: 2000
        repeat: false
        onTriggered: {
            if (root.connected && root.ip.length === 0)
                root.refreshDetail();
        }
    }

    Process {
        id: detailProc
        environment: ({ LC_ALL: "C" })
        command: [
            "sh", "-c",
            "nmcli -t -f IP4.ADDRESS device show \"$1\"; echo ---; nmcli -t -f ACTIVE,FREQ dev wifi list ifname \"$1\" --rescan no",
            "--",
            root.device ? root.device.name : "wlan0"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!root.connected) {
                    root.ip = "";
                    root.band = "";
                    return;
                }
                let foundIp = "";
                let foundBand = "";
                const parts = this.text.split("---");
                if (parts.length > 0) {
                    for (const line of parts[0].trim().split("\n")) {
                        const idx = line.indexOf(":");
                        if (idx === -1)
                            continue;
                        const val = line.slice(idx + 1).trim();
                        if (val.length > 0) {
                            foundIp = val.split("/")[0];
                            break;
                        }
                    }
                }
                if (parts.length > 1) {
                    for (const line of parts[1].trim().split("\n")) {
                        if (!line.startsWith("yes:"))
                            continue;
                        const mhz = parseInt(line.slice(4));
                        if (!isNaN(mhz) && mhz > 0) {
                            if (mhz >= 5900)
                                foundBand = "6 GHz";
                            else if (mhz >= 4900)
                                foundBand = "5 GHz";
                            else
                                foundBand = "2.4 GHz";
                        }
                        break;
                    }
                }
                root.ip = foundIp;
                root.band = foundBand;
                if (root.connected && foundIp.length === 0 && !root._dhcpRetried) {
                    root._dhcpRetried = true;
                    dhcpRetryTimer.restart();
                }
            }
        }
        onExited: {
            if (root._detailPending) {
                root._detailPending = false;
                if (root.connected && root.device)
                    detailProc.running = true;
            }
        }
    }
}
