import QtQuick
import Quickshell
import Quickshell.Services.UPower
import "./"

DropdownCard {
    id: root

    readonly property var dev: Battery.laptopDevice
    readonly property real rate: dev ? dev.changeRate : 0
    readonly property real timeSec: {
        if (!dev)
            return 0;
        if (Battery.isCharging)
            return dev.timeToFull;
        if (Battery.isDischarging)
            return dev.timeToEmpty;
        return 0;
    }
    readonly property string timeStr: Battery.formatDuration(timeSec)
    readonly property int profBase: 3
    readonly property int otherBase: Battery.powerProfilesAvailable ? 5 : 3

    lastVi: otherBase + Math.max(1, Battery.otherDevices.length)

    CardSection {
        card: root

        CardHeader {
            card: root
            text: "Battery"
            vi: 0
        }

        CardIconRow {
            card: root
            vi: 1
            icon: Battery.batteryIcon
            label: Battery.stateLabel
            value: Battery.batteryValue + "%"

            CardBar {
                value: Battery.batteryValue / 100
                low: !Battery.isCharging && Battery.batteryValue <= 20
            }
        }

        Column {
            x: 42
            width: root.cardW - 32 - 42
            topPadding: 4
            opacity: root.lineOpacity(2)
            transform: Translate {
                y: root.lineShift(2)
            }

            KvRow {
                visible: root.timeStr.length > 0
                label: Battery.isCharging ? "Full in" : "Time left"
                value: root.timeStr
            }

            KvRow {
                visible: root.rate > 0.05
                label: Battery.isCharging ? "Charging at" : "Power draw"
                value: root.rate.toFixed(1) + " W"
            }

            KvRow {
                visible: root.dev && root.dev.healthSupported
                label: "Health"
                value: root.dev ? Math.round(root.dev.healthPercentage) + "%" : ""
            }

            KvRow {
                visible: root.dev && root.dev.energyCapacity > 0
                label: "Energy"
                value: root.dev ? root.dev.energy.toFixed(1) + " / " + root.dev.energyCapacity.toFixed(1) + " Wh" : ""
            }
        }
    }

    CardSection {
        card: root
        visible: Battery.powerProfilesAvailable
        showDivider: true

        CardHeader {
            card: root
            text: "Power mode"
            vi: root.profBase
        }

        Rectangle {
            x: 42
            width: root.cardW - 32 - 42
            height: 34
            radius: 10
            color: Theme.colCrust
            opacity: root.lineOpacity(root.profBase + 1)
            transform: Translate {
                y: root.lineShift(root.profBase + 1)
            }

            Item {
                id: segInner
                anchors.fill: parent
                anchors.margins: 3
                readonly property real btnW: (width - 8) / 3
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
                    height: 28
                    radius: 7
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
                        label: "Saver"
                        profile: PowerProfile.PowerSaver
                    }

                    ProfileBtn {
                        width: segInner.btnW
                        label: "Balanced"
                        profile: PowerProfile.Balanced
                    }

                    ProfileBtn {
                        width: segInner.btnW
                        label: "Performance"
                        profile: PowerProfile.Performance
                    }
                }
            }
        }
    }

    CardSection {
        card: root
        showDivider: true

        CardHeader {
            card: root
            text: "Other devices"
            vi: root.otherBase
        }

        Text {
            visible: Battery.otherDevices.length === 0
            x: 42
            width: root.cardW - 32 - 42
            height: 30
            topPadding: 2
            bottomPadding: 4
            verticalAlignment: Text.AlignVCenter
            text: "No other devices"
            color: Theme.colMuted
            opacity: root.lineOpacity(root.otherBase + 1)
            transform: Translate {
                y: root.lineShift(root.otherBase + 1)
            }
            font {
                family: Theme.fontFamily
                pixelSize: 12
                weight: Font.Medium
            }
        }

        Repeater {
            model: ScriptModel {
                values: Battery.otherDevices
            }

            CardIconRow {
                required property var modelData
                required property int index
                readonly property int pct: Math.round(modelData.percentage * 100)
                card: root
                vi: root.otherBase + 1 + index
                icon: Battery.deviceIcon(modelData.type)
                label: modelData.model || UPowerDeviceType.toString(modelData.type)
                value: pct + "%"

                CardBar {
                    value: modelData.percentage
                    low: pct <= 20
                }
            }
        }
    }

    component KvRow: Item {
        id: kv
        property string label: ""
        property string value: ""
        width: parent ? parent.width : 0
        height: 22

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: kv.label
            color: Theme.colSubtle
            font {
                family: Theme.fontFamily
                pixelSize: 12
                weight: Font.Medium
            }
        }

        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: kv.value
            color: Theme.colFg
            font {
                family: Theme.fontFamily
                pixelSize: 12
                bold: true
                features: ({ "tnum": 1 })
            }
        }
    }

    component ProfileBtn: Rectangle {
        id: pb
        property string label: ""
        property int profile: PowerProfile.Balanced
        readonly property bool selected: PowerProfiles.profile === profile

        height: 28
        radius: 7
        color: !selected && pbArea.containsMouse ? Theme.colSurface : "transparent"

        Text {
            anchors.centerIn: parent
            text: pb.label
            color: pb.selected ? Theme.colBg : (pbArea.containsMouse ? Theme.colFg : Theme.colText2)
            Behavior on color {
                ColorAnimation {
                    duration: 140
                }
            }
            font {
                family: Theme.fontFamily
                pixelSize: 12
                bold: true
            }
        }

        MouseArea {
            id: pbArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: PowerProfiles.profile = pb.profile
        }
    }
}
