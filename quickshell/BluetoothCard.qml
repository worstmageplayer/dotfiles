import QtQuick
import Quickshell
import Quickshell.Bluetooth as Bt
import "./"

DropdownCard {
    id: root

    lastVi: BluetoothSvc.enabled ? 2 + BluetoothSvc.pairedDevices.length : 1

    CardSection {
        card: root

        CardHeader {
            card: root
            text: "Bluetooth"
            vi: 0
        }

        CardIconRow {
            card: root
            vi: 1
            icon: BluetoothSvc.icon
            iconInteractive: true
            iconOff: !BluetoothSvc.enabled
            label: {
                if (!BluetoothSvc.enabled)
                    return "Bluetooth off";
                if (BluetoothSvc.connectedDevices.length === 1)
                    return BluetoothSvc.connectedDevices[0].name || BluetoothSvc.connectedDevices[0].deviceName || BluetoothSvc.connectedDevices[0].address;
                if (BluetoothSvc.connectedDevices.length > 1)
                    return BluetoothSvc.connectedDevices.length + " connected";
                return "Not connected";
            }
            value: !BluetoothSvc.enabled ? "off" : ""
            valueMuted: !BluetoothSvc.enabled
            subtitle: {
                if (!BluetoothSvc.enabled)
                    return "";
                const n = BluetoothSvc.pairedDevices.length;
                return n === 1 ? "1 paired device" : n + " paired devices";
            }
            onIconClicked: BluetoothSvc.toggleAdapter()
        }

        Column {
            visible: BluetoothSvc.enabled
            width: root.cardW - 32
            leftPadding: 38
            topPadding: 2
            bottomPadding: 4
            spacing: 2

            Repeater {
                model: ScriptModel {
                    values: BluetoothSvc.pairedDevices
                }

                CardListRow {
                    id: devRow
                    required property var modelData
                    required property int index
                    readonly property bool connecting: modelData.state === Bt.BluetoothDeviceState.Connecting
                    readonly property bool disconnecting: modelData.state === Bt.BluetoothDeviceState.Disconnecting
                    card: root
                    vi: 2 + index
                    label: modelData.name || modelData.deviceName || modelData.address
                    active: modelData.connected
                    busy: connecting || disconnecting
                    onClicked: {
                        if (modelData.connected)
                            modelData.disconnect();
                        else
                            modelData.connect();
                    }

                    Text {
                        visible: devRow.connecting || devRow.disconnecting || devRow.modelData.batteryAvailable
                        anchors.verticalCenter: parent.verticalCenter
                        text: {
                            if (devRow.connecting)
                                return "connecting";
                            if (devRow.disconnecting)
                                return "disconnecting";
                            return Math.round(devRow.modelData.battery * 100) + "%";
                        }
                        color: devRow.modelData.connected ? Theme.colSubtle : Theme.colMuted
                        font {
                            family: Theme.fontFamily
                            pixelSize: 12
                            weight: Font.Medium
                            features: ({ "tnum": 1 })
                        }
                    }
                }
            }

            CardListRow {
                card: root
                vi: 2 + BluetoothSvc.pairedDevices.length
                leadingGlyph: "\udb81\udc15"
                label: "Pair a new device"
                onClicked: {
                    root.close();
                    BluetoothSvc.openBlueman();
                }
            }
        }
    }
}
