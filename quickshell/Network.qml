pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Networking
import QtQuick

Singleton {
    id: root

    readonly property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) || null
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property var activeWifi: {
        if (!wifiDevice || !wifiEnabled)
            return null;
        return wifiDevice.networks.values.find(n => n.connected) || null;
    }
    readonly property bool wifiConnected: activeWifi !== null
    readonly property string wifiSsid: activeWifi ? activeWifi.name : ""
    readonly property int wifiSignal: activeWifi ? Math.round(activeWifi.signalStrength * 100) : 0
    readonly property string wifiIcon: {
        if (!wifiEnabled)
            return "\udb82\udd2d";
        if (!wifiConnected)
            return "\udb82\udd2f";
        return iconForSignal(wifiSignal);
    }

    readonly property var sortedNetworks: {
        if (!wifiDevice || !wifiEnabled)
            return [];
        const list = wifiDevice.networks.values.filter(n => n && n.name && n.name.length > 0);
        list.sort((a, b) => {
            if (a.connected !== b.connected)
                return a.connected ? -1 : 1;
            if (a.known !== b.known)
                return a.known ? -1 : 1;
            return b.signalStrength - a.signalStrength;
        });
        return list.slice(0, 10);
    }

    property string wifiBand: ""
    property string wifiIp: ""
    readonly property string wifiDetail: {
        if (wifiBand && wifiIp)
            return wifiBand + " · " + wifiIp;
        if (wifiBand)
            return wifiBand;
        if (wifiIp)
            return wifiIp;
        return "Connected";
    }

    property bool vpnConnected: false
    property string vpnName: ""
    property string vpnConnectionName: ""
    property string vpnProtocol: ""
    property bool vpnBusy: false

    function iconForSignal(sig) {
        if (sig <= 20)
            return "\udb82\udd2f";
        if (sig <= 40)
            return "\udb82\udd1f";
        if (sig <= 60)
            return "\udb82\udd22";
        if (sig <= 80)
            return "\udb82\udd25";
        return "\udb82\udd28";
    }

    function toggleWifi() {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }

    function refreshWifiDetail() {
        if (!wifiConnected || !wifiDevice) {
            wifiBand = "";
            wifiIp = "";
            return;
        }
        wifiDetailProc.running = false;
        wifiDetailProc.running = true;
    }

    function refreshVpn() {
        vpnProc.running = true;
    }

    function disconnectVpn() {
        if (!vpnConnected || !vpnConnectionName || vpnBusy)
            return;
        vpnBusy = true;
        vpnDownProc.command = ["nmcli", "connection", "down", vpnConnectionName];
        vpnDownProc.running = true;
    }

    function openProtonVpn() {
        protonLaunchProc.running = false;
        protonLaunchProc.running = true;
    }

    Timer {
        id: debounceTimer
        interval: 150
        repeat: false
        onTriggered: root.refreshVpn()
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
        id: wifiDetailProc
        command: ["sh", "-c", "nmcli -t -f IP4.ADDRESS device show " + (root.wifiDevice ? root.wifiDevice.name : "wlan0") + "; echo ---; nmcli -t -f ACTIVE,FREQ dev wifi list --rescan no"]
        stdout: StdioCollector {
            onStreamFinished: {
                let ip = "";
                let band = "";
                const parts = this.text.split("---");
                if (parts.length > 0) {
                    const ipLines = parts[0].trim().split("\n");
                    for (const line of ipLines) {
                        const idx = line.indexOf(":");
                        if (idx === -1)
                            continue;
                        const val = line.slice(idx + 1).trim();
                        if (val.length > 0) {
                            ip = val.split("/")[0];
                            break;
                        }
                    }
                }
                if (parts.length > 1) {
                    const freqLines = parts[1].trim().split("\n");
                    for (const line of freqLines) {
                        if (!line.startsWith("yes:"))
                            continue;
                        const mhz = parseInt(line.slice(4));
                        if (!isNaN(mhz)) {
                            if (mhz >= 5900)
                                band = "6 GHz";
                            else if (mhz >= 4900)
                                band = "5 GHz";
                            else
                                band = "2.4 GHz";
                        }
                        break;
                    }
                }
                root.wifiIp = ip;
                root.wifiBand = band;
            }
        }
    }

    Process {
        id: vpnProc
        running: true
        command: ["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show", "--active"]
        stdout: StdioCollector {
            onStreamFinished: {
                let foundRaw = "";
                let foundName = "";
                let foundProto = "";
                const lines = this.text.trim().split("\n");
                for (const line of lines) {
                    const sep = line.lastIndexOf(":");
                    if (sep === -1)
                        continue;
                    const type = line.slice(sep + 1);
                    if (type === "vpn" || type === "wireguard") {
                        foundRaw = line.slice(0, sep).replace(/\\:/g, ":");
                        foundName = foundRaw.replace(/^ProtonVPN\s+/i, "");
                        foundProto = type === "wireguard" ? "WireGuard" : "OpenVPN";
                        break;
                    }
                }
                root.vpnConnected = foundName.length > 0;
                root.vpnConnectionName = foundRaw;
                root.vpnName = foundName;
                root.vpnProtocol = foundProto;
                root.vpnBusy = false;
            }
        }
    }

    Process {
        id: vpnDownProc
        onExited: root.refreshVpn()
    }

    Process {
        id: protonLaunchProc
        command: ["sh", "-c", "pgrep -f protonvpn-app >/dev/null || nohup protonvpn-app >/dev/null 2>&1 & hyprctl monitors -j | grep -q '\"special:magic\"' || hyprctl dispatch 'hl.dsp.workspace.toggle_special(\"magic\")'"]
    }
}
