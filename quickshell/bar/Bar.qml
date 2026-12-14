import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.cards
import qs.components
import qs.services

PanelWindow {
    id: root

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    color: Theme.colBg

    property var activeCard: null

    MouseArea {
        anchors.fill: parent
        onClicked: root.activeCard?.close()
    }

    TextMetrics {
        id: pctMetrics
        font {
            family: Theme.fontFamily
            pixelSize: Theme.fontSize
            bold: true
            features: ({ "tnum": 1 })
        }
        text: "100%"
    }

    TextMetrics {
        id: clockMetrics
        font: pctMetrics.font
        text: "00:00"
    }

    FontMetrics {
        id: barFontMetrics
        font: pctMetrics.font
    }

    readonly property real iconCapOffset: Math.floor((root.implicitHeight - Math.ceil(barFontMetrics.height)) / 2) + barFontMetrics.ascent - barFontMetrics.capitalHeight / 2 - root.implicitHeight / 2

    RowLayout {
        anchors.fill: parent
        spacing: 0

        WorkspaceStrip {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 6
        }

        RowLayout {
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignRight
            spacing: 0

            BarModule {
                id: vpnBar
                card: vpnCard
                dimmed: !VpnService.connected

                VpnBadge {
                    anchors.verticalCenter: parent.verticalCenter
                    fgColor: vpnBar.fgColor
                }

                BarText {
                    visible: VpnService.connected && VpnService.name.length > 0
                    width: Math.min(implicitWidth, 120)
                    text: VpnService.name
                    elide: Text.ElideRight
                    color: vpnBar.fgColor
                }
            }

            BarModule {
                id: wifiBar
                card: wifiCard
                dimmed: !WifiService.enabled || !WifiService.connected

                BarIcon {
                    name: "wifi"
                    level: WifiService.connected ? WifiService.signal / 100 : 0
                    off: !WifiService.enabled
                    color: wifiBar.fgColor
                }

                BarText {
                    visible: WifiService.connected && WifiService.ssid.length > 0
                    width: Math.min(implicitWidth, 160)
                    text: WifiService.ssid
                    elide: Text.ElideRight
                    color: wifiBar.fgColor
                }
            }

            BarModule {
                id: btBar
                card: bluetoothCard
                dimmed: !BluetoothService.enabled

                BarIcon {
                    name: "bluetooth"
                    off: !BluetoothService.enabled
                    connected: BluetoothService.connected
                    color: btBar.fgColor
                }
            }

            BarModule {
                id: brightnessBar
                itemSpacing: Theme.barCompactGap
                onWheeled: delta => BrightnessService.step(delta)

                BarIcon {
                    name: "brightness"
                    level: BrightnessService.percent / 100
                    color: brightnessBar.fgColor
                }

                BarText {
                    width: Math.ceil(pctMetrics.width)
                    horizontalAlignment: Text.AlignRight
                    tnum: true
                    text: BrightnessService.percent + "%"
                    color: brightnessBar.fgColor
                }
            }

            BarModule {
                id: volumeBar
                card: volumeCard
                itemSpacing: Theme.barCompactGap
                dimmed: AudioService.muted
                onWheeled: delta => AudioService.stepVolume(delta > 0 ? 1 : -1)

                BarIcon {
                    name: "volume"
                    level: AudioService.volume
                    off: AudioService.muted
                    color: volumeBar.fgColor
                }

                BarText {
                    width: Math.ceil(pctMetrics.width)
                    horizontalAlignment: Text.AlignRight
                    tnum: true
                    text: AudioService.volumePercent + "%"
                    color: volumeBar.fgColor
                }
            }

            BarModule {
                id: batteryBar
                card: batteryCard
                itemSpacing: Theme.barCompactGap

                BarIcon {
                    name: "battery"
                    level: BatteryService.percent / 100
                    charging: BatteryService.charging
                    low: BatteryService.percent <= 20
                    color: batteryBar.fgColor
                }

                BarText {
                    width: Math.ceil(pctMetrics.width)
                    horizontalAlignment: Text.AlignRight
                    tnum: true
                    text: BatteryService.percent + "%"
                    color: batteryBar.fgColor
                }
            }

            BarModule {
                id: powerBar
                card: powerCard

                BarIcon {
                    name: "power"
                    color: powerBar.fgColor
                }
            }
        }
    }

    BarModule {
        id: clockBar
        anchors.centerIn: parent
        height: root.implicitHeight
        card: clockCard

        BarText {
            width: Math.ceil(clockMetrics.width)
            horizontalAlignment: Text.AlignHCenter
            tnum: true
            text: ClockService.time
            color: clockBar.fgColor
        }
    }

    ClockCard { id: clockCard; bar: root; anchorItem: clockBar }
    BluetoothCard { id: bluetoothCard; bar: root; anchorItem: btBar }
    VpnCard { id: vpnCard; bar: root; anchorItem: vpnBar }
    WifiCard { id: wifiCard; bar: root; anchorItem: wifiBar }
    BatteryCard { id: batteryCard; bar: root; anchorItem: batteryBar }
    PowerCard { id: powerCard; bar: root; anchorItem: powerBar }
    VolumeCard { id: volumeCard; bar: root; anchorItem: volumeBar }

    component BarIcon: Icon {
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.iconCapOffset
        size: Theme.iconBarSize
        strokeWidth: Theme.iconBarStroke
        cutColor: Theme.colBg
    }
}
