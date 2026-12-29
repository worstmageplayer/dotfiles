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
            return deviceName(a).localeCompare(deviceName(b));
        });
        return list;
    }
    readonly property var connectedDevices: pairedDevices.filter(d => d.connected)
    readonly property bool connected: enabled && connectedDevices.length > 0

    function deviceName(dev) {
        if (!dev)
            return "";
        return dev.name || dev.deviceName || dev.address || "";
    }

    function toggleAdapter() {
        if (adapter)
            adapter.enabled = !adapter.enabled;
    }

    function toggleDevice(dev) {
        if (!dev)
            return;
        if (dev.state === Bt.BluetoothDeviceState.Connecting || dev.state === Bt.BluetoothDeviceState.Disconnecting)
            return;
        if (dev.connected)
            dev.disconnect();
        else
            dev.connect();
    }

    function openManager() {
        Quickshell.execDetached(["blueman-manager"]);
    }
}
