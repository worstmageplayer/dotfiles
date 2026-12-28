import QtQuick
import Quickshell
import Quickshell.Bluetooth as Bt
import qs.components
import qs.services

DropdownCard {
    id: root

    CardSection {
        CardIconRow {
            twoLine: true
            icon: "bluetooth"
            iconInteractive: true
            iconOff: !BluetoothService.enabled
            iconConnected: BluetoothService.connected
            label: {
                if (!BluetoothService.enabled)
                    return "Bluetooth";
                if (BluetoothService.connectedDevices.length === 1)
                    return BluetoothService.deviceName(BluetoothService.connectedDevices[0]);
                if (BluetoothService.connectedDevices.length > 1)
                    return BluetoothService.connectedDevices.length + " connected";
                return "Bluetooth";
            }
            value: {
                if (!BluetoothService.enabled || BluetoothService.connectedDevices.length !== 1)
                    return "";
                const dev = BluetoothService.connectedDevices[0];
                return dev && dev.batteryAvailable ? Math.round(dev.battery * 100) + "%" : "";
            }
            subtitle: {
                if (!BluetoothService.enabled)
                    return "";
                const n = BluetoothService.pairedDevices.length;
                return n === 1 ? "1 paired" : n + " paired";
            }
            onIconClicked: BluetoothService.toggleAdapter()
        }

        InlineDrawer {
            open: BluetoothService.enabled
            contentHeight: btList.implicitHeight

            CardList {
                id: btList

                Repeater {
                    model: ScriptModel {
                        values: BluetoothService.pairedDevices
                    }

                    CardListRow {
                        required property var modelData
                        required property int index
                        readonly property bool connecting: modelData.state === Bt.BluetoothDeviceState.Connecting
                        readonly property bool disconnecting: modelData.state === Bt.BluetoothDeviceState.Disconnecting
                        label: BluetoothService.deviceName(modelData)
                        status: modelData.batteryAvailable ? Math.round(modelData.battery * 100) + "%" : ""
                        active: modelData.connected
                        busy: connecting || disconnecting
                        onClicked: BluetoothService.toggleDevice(modelData)
                    }
                }

                CardListRow {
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
}
