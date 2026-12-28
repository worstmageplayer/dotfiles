import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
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

    IdleInhibitor {
        window: root
        enabled: KeepAwakeService.active
    }

    MouseArea {
        anchors.fill: parent
        onClicked: dropdown.close()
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

    Item {
        anchors {
            left: parent.left
            leftMargin: 6
            top: parent.top
            bottom: parent.bottom
        }
        width: Math.max(0, clockBar.x - 14)
        clip: true

        WorkspaceStrip {
            height: parent.height
        }
    }

    RowLayout {
        anchors {
            right: parent.right
            top: parent.top
            bottom: parent.bottom
        }
        spacing: 0

        BarModule {
            id: vpnBar
            cardHost: dropdown
            page: vpnCard
            dimmed: !VpnService.connected && !VpnService.busy

            VpnBadge {
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: root.iconCapOffset
                fgColor: vpnBar.fgColor
                cutColor: Theme.colBg
                connected: VpnService.connected
                connecting: VpnService.busy
                country: VpnService.activeCountry
            }
        }

        BarModule {
            id: wifiBar
            cardHost: dropdown
            page: wifiCard
            dimmed: !WifiService.enabled || !WifiService.connected

            BarIcon {
                name: "wifi"
                level: WifiService.connected ? WifiService.signal / 100 : 0
                off: !WifiService.enabled
                color: wifiBar.fgColor
            }
        }

        BarModule {
            id: btBar
            cardHost: dropdown
            page: bluetoothCard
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
            cardHost: dropdown
            page: displayCard
            itemSpacing: Theme.barCompactGap
            onStepped: steps => BrightnessService.step(steps)

            BarIcon {
                name: "brightness"
                level: BrightnessService.percent / 100
                color: brightnessBar.fgColor
            }

            BarPercent {
                value: BrightnessService.percent
                color: brightnessBar.fgColor
            }
        }

        BarModule {
            id: volumeBar
            cardHost: dropdown
            page: volumeCard
            itemSpacing: Theme.barCompactGap
            dimmed: AudioService.muted
            onStepped: steps => AudioService.stepVolume(AudioService.defaultSink, steps)

            BarIcon {
                name: "volume"
                level: AudioService.volume
                off: AudioService.muted
                color: volumeBar.fgColor
            }

            BarPercent {
                value: AudioService.volumePercent
                color: volumeBar.fgColor
            }
        }

        BarModule {
            id: batteryBar
            cardHost: dropdown
            page: batteryCard
            itemSpacing: Theme.barCompactGap

            BarIcon {
                name: "battery"
                level: BatteryService.percent / 100
                charging: BatteryService.charging
                low: BatteryService.low
                color: batteryBar.fgColor
            }

            BarPercent {
                value: BatteryService.percent
                color: batteryBar.fgColor
            }
        }

        BarModule {
            id: powerBar
            cardHost: dropdown
            page: powerCard

            BarIcon {
                name: "power"
                awake: KeepAwakeService.active
                color: powerBar.fgColor
            }
        }
    }

    BarModule {
        id: clockBar
        anchors.centerIn: parent
        height: root.implicitHeight
        cardHost: dropdown
        page: clockCard

        BarText {
            width: Math.ceil(clockMetrics.width)
            horizontalAlignment: Text.AlignHCenter
            tnum: true
            text: ClockService.time
            color: clockBar.fgColor
        }
    }

    DropdownCard {
        id: dropdown
        bar: root

        ClockCard { id: clockCard; host: dropdown; anchorItem: clockBar }
        BluetoothCard { id: bluetoothCard; host: dropdown; anchorItem: btBar }
        VpnCard { id: vpnCard; host: dropdown; anchorItem: vpnBar }
        WifiCard { id: wifiCard; host: dropdown; anchorItem: wifiBar }
        BatteryCard { id: batteryCard; host: dropdown; anchorItem: batteryBar }
        DisplayCard { id: displayCard; host: dropdown; anchorItem: brightnessBar }
        PowerCard { id: powerCard; host: dropdown; anchorItem: powerBar }
        VolumeCard { id: volumeCard; host: dropdown; anchorItem: volumeBar }
    }

    component BarPercent: BarText {
        property int value: 0
        width: Math.ceil(pctMetrics.width)
        horizontalAlignment: Text.AlignRight
        tnum: true
        text: value + "%"
    }

    component BarIcon: Icon {
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.iconCapOffset
        size: Theme.iconBarSize
        strokeWidth: Theme.iconBarStroke
        cutColor: Theme.colBg
    }
}
