import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs
import qs.components
import qs.services

DropdownCard {
    id: root

    onCardOpened: BatteryService.refreshConservation()

    CardSection {
        CardHeader {
            text: "Battery"
        }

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

                KvRow {
                    visible: BatteryService.timeText.length > 0
                    label: BatteryService.charging ? "Full in" : "Time left"
                    value: BatteryService.timeText
                }

                KvRow {
                    visible: BatteryService.powerRate > 0.05
                    label: BatteryService.charging ? "Charging at" : "Power draw"
                    value: BatteryService.powerRate.toFixed(1) + " W"
                }

                KvRow {
                    visible: BatteryService.healthSupported
                    label: "Health"
                    value: BatteryService.healthPercent + "%"
                }

                KvRow {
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
                status: BatteryService.conservationMode ? "on" : "off"
                onClicked: BatteryService.toggleConservation()
            }
        }
    }

    CardSection {
        visible: BatteryService.powerProfilesAvailable
        showDivider: true

        CardHeader {
            text: "Power mode"
        }

        CardRow {
            height: Theme.buttonHeight + 6

            Rectangle {
                x: Theme.cardIconCol
                width: parent.width - Theme.cardIconCol
                height: parent.height
                radius: Theme.radiusLg
                color: Theme.colCrust

                Item {
                    id: segInner
                    anchors.fill: parent
                    anchors.margins: 3
                    readonly property real btnW: (width - 8) / 3
                    readonly property real btnRadius: Theme.radiusLg - anchors.margins
                    readonly property int activeIdx: {
                        if (PowerProfiles.profile === PowerProfile.PowerSaver)
                            return 0;
                        if (PowerProfiles.profile === PowerProfile.Performance)
                            return 2;
                        return 1;
                    }

                    Rectangle {
                        x: segInner.activeIdx * (segInner.btnW + 4)
                        y: 0
                        width: segInner.btnW
                        height: Theme.buttonHeight
                        radius: segInner.btnRadius
                        color: Theme.colHov

                        Behavior on x {
                            NumberAnimation {
                                duration: 180
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    Row {
                        anchors.fill: parent
                        spacing: 4

                        ProfileBtn {
                            width: segInner.btnW
                            radius: segInner.btnRadius
                            label: "Saver"
                            profile: PowerProfile.PowerSaver
                        }

                        ProfileBtn {
                            width: segInner.btnW
                            radius: segInner.btnRadius
                            label: "Balanced"
                            profile: PowerProfile.Balanced
                        }

                        ProfileBtn {
                            width: segInner.btnW
                            radius: segInner.btnRadius
                            label: "Performance"
                            profile: PowerProfile.Performance
                        }
                    }
                }
            }
        }
    }

    CardSection {
        showDivider: true

        CardHeader {
            text: "Other devices"
        }

        CardEmpty {
            visible: BatteryService.otherDevices.length === 0
            text: "No other devices"
        }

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

    component KvRow: Item {
        id: kv
        property string label: ""
        property string value: ""
        width: parent ? parent.width : 0
        height: Theme.controlHeight

        UiText {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: kv.label
            color: Theme.colSubtle
            font.weight: Font.Medium
        }

        UiText {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: kv.value
            font.bold: true
            tnum: true
        }
    }

    component ProfileBtn: HoverSurface {
        id: pb
        property string label: ""
        property int profile: PowerProfile.Balanced
        readonly property bool selected: PowerProfiles.profile === profile

        height: Theme.buttonHeight
        showFill: !selected
        onClicked: PowerProfiles.profile = pb.profile

        UiText {
            anchors.centerIn: parent
            text: pb.label
            color: pb.selected ? Theme.colBg : pb.ink
            font.bold: true

            Behavior on color {
                ColorAnimation {
                    duration: 140
                }
            }
        }
    }
}
