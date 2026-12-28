import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs
import qs.components
import qs.services

DropdownCard {
    id: root

    readonly property var powerProfileList: [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance]
    readonly property int profileIndex: {
        if (PowerProfiles.profile === PowerProfile.PowerSaver)
            return 0;
        if (PowerProfiles.profile === PowerProfile.Performance)
            return 2;
        return 1;
    }

    onCardOpened: BatteryService.refreshConservation()

    CardSection {
        CardIconRow {
            icon: "battery"
            iconLevel: BatteryService.percent / 100
            iconCharging: BatteryService.charging
            iconLow: BatteryService.low
            label: BatteryService.stateLabel
            value: BatteryService.percent + "%"

            CardBar {
                value: BatteryService.percent / 100
                low: BatteryService.low
                charging: BatteryService.charging
            }
        }

        CardRow {
            height: statsCol.implicitHeight

            Column {
                id: statsCol
                x: Theme.cardIconCol
                width: parent.width - Theme.cardIconCol
                topPadding: 4

                CardKvRow {
                    label: BatteryService.charging ? "Full in" : "Time left"
                    value: BatteryService.timeText.length > 0 ? BatteryService.timeText : "—"
                    valueColor: BatteryService.timeText.length > 0 ? Theme.colFg : Theme.colMuted
                }

                CardKvRow {
                    label: BatteryService.charging ? "Charging at" : "Power draw"
                    value: BatteryService.powerRate > 0.05 ? BatteryService.powerRate.toFixed(1) + " W" : "—"
                    valueColor: BatteryService.powerRate > 0.05 ? Theme.colFg : Theme.colMuted
                }

                CardKvRow {
                    visible: BatteryService.healthSupported
                    label: "Health"
                    value: BatteryService.healthPercent + "%"
                }

                CardKvRow {
                    visible: BatteryService.energyCapacity > 0
                    label: "Energy"
                    value: BatteryService.energy.toFixed(1) + " / " + BatteryService.energyCapacity.toFixed(1) + " Wh"
                }
            }
        }

        CardList {
            visible: BatteryService.conservationSupported
            topPadding: 6
            bottomPadding: 2

            CardListRow {
                label: "Conservation mode"
                active: BatteryService.conservationMode
                busy: BatteryService.conservationBusy
                onClicked: BatteryService.toggleConservation()
            }
        }
    }

    CardSection {
        visible: BatteryService.powerProfilesAvailable
        showDivider: true

        CardSegmentedRow {
            icon: "power-mode"
            iconLevel: root.profileIndex / 2
            labels: ["Saver", "Balanced", "Performance"]
            activeIndex: root.profileIndex
            onPicked: idx => {
                PowerProfiles.profile = root.powerProfileList[idx];
            }
        }
    }

    CardSection {
        visible: BatteryService.otherDevices.length > 0
        showDivider: true

        Repeater {
            model: ScriptModel {
                values: BatteryService.otherDevices
            }

            CardIconRow {
                required property var modelData
                required property int index
                readonly property int pct: Math.round(modelData.percentage * 100)
                icon: BatteryService.deviceIcon(modelData.type)
                iconLevel: modelData.percentage
                iconLow: pct <= BatteryService.lowThreshold
                label: modelData.model || UPowerDeviceType.toString(modelData.type)
                value: pct + "%"

                CardBar {
                    value: modelData.percentage
                    low: pct <= BatteryService.lowThreshold
                }
            }
        }
    }
}
