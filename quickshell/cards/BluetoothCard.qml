import QtQuick
import Quickshell
import Quickshell.Bluetooth as Bt
import qs.components
import qs.services

DropdownCard {
    id: root

    CardSection {
        CardHeader {
            text: "Bluetooth"
            vi: 0
        }

        CardIconRow {
            vi: 1
            icon: "bluetooth"
            iconInteractive: true
            iconOff: !BluetoothService.enabled
            iconConnected: BluetoothService.connected
            label: {
                if (!BluetoothService.enabled)
                    return "Bluetooth off";
                if (BluetoothService.connectedDevices.length === 1)
                    return BluetoothService.deviceName(BluetoothService.connectedDevices[0]);
                if (BluetoothService.connectedDevices.length > 1)
                    return BluetoothService.connectedDevices.length + " connected";
                return "Not connected";
            }
            value: !BluetoothService.enabled ? "off" : ""
            valueMuted: !BluetoothService.enabled
            subtitle: {
                if (!BluetoothService.enabled)
                    return "";
                const n = BluetoothService.pairedDevices.length;
                return n === 1 ? "1 paired device" : n + " paired devices";
            }
            onIconClicked: BluetoothService.toggleAdapter()
        }

        CardList {
            visible: BluetoothService.enabled

            Repeater {
                model: ScriptModel {
                    values: BluetoothService.pairedDevices
                }

                CardListRow {
                    required property var modelData
                    required property int index
                    readonly property bool connecting: modelData.state === Bt.BluetoothDeviceState.Connecting
                    readonly property bool disconnecting: modelData.state === Bt.BluetoothDeviceState.Disconnecting
                    vi: 2 + index
                    label: BluetoothService.deviceName(modelData)
                    status: {
                        if (connecting)
                            return "connecting";
                        if (disconnecting)
                            return "disconnecting";
                        if (modelData.batteryAvailable)
                            return Math.round(modelData.battery * 100) + "%";
                        return "";
                    }
                    active: modelData.connected
                    busy: connecting || disconnecting
                    onClicked: BluetoothService.toggleDevice(modelData)
                }
            }

            CardListRow {
                vi: 2 + BluetoothService.pairedDevices.length
                leadingIcon: "plus"
                label: "Pair a new device"
                onClicked: {
                    root.close();
                    BluetoothService.openManager();
                }
            }
        }
    }
}
