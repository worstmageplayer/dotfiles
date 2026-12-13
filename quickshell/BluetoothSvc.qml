pragma Singleton

import Quickshell
import Quickshell.Bluetooth as Bt

Singleton {
    id: root

    readonly property var adapter: Bt.Bluetooth.defaultAdapter
    readonly property bool enabled: adapter ? adapter.enabled : false
    readonly property var pairedDevices: {
        const list = Bt.Bluetooth.devices.values.filter(d => d && d.paired);
        list.sort((a, b) => {
            if (a.connected !== b.connected)
                return a.connected ? -1 : 1;
            const an = a.name || a.deviceName || a.address || "";
            const bn = b.name || b.deviceName || b.address || "";
            return an.localeCompare(bn);
        });
        return list;
    }
    readonly property var connectedDevices: pairedDevices.filter(d => d.connected)
    readonly property bool connected: enabled && connectedDevices.length > 0
    readonly property string icon: {
        if (!enabled)
            return "\udb80\udcb2";
        if (connected)
            return "\udb80\udcb1";
        return "\udb80\udcaf";
    }

    function toggleAdapter() {
        if (adapter)
            adapter.enabled = !adapter.enabled;
    }

    function openBlueman() {
        Quickshell.execDetached(["blueman-manager"]);
    }
}
