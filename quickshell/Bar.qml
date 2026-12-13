import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import "./"

PanelWindow {
    id: root

    anchors { top: true; left: true; right: true }
    implicitHeight: 28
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
    TextMetrics { id: clockMetrics; font: pctMetrics.font; text: "00:00" }
    FontMetrics { id: barFontMetrics; font: pctMetrics.font }
    readonly property real iconCapOffset: Math.floor((root.implicitHeight - Math.ceil(barFontMetrics.height)) / 2) + barFontMetrics.ascent - barFontMetrics.capitalHeight / 2 - root.implicitHeight / 2

    RowLayout {
        anchors.fill: parent
        spacing: 0

        RowLayout {
            id: leftSide
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 6
            spacing: 0

            Item {
                id: specialBar
                property bool isActive: Hyprland.focusedMonitor?.lastIpcObject?.specialWorkspace?.name === "special:magic"
                readonly property color dotColor: specialArea.containsMouse ? Theme.colHov : Theme.colFg
                implicitWidth: 24
                Layout.fillHeight: true

                Connections {
                    target: Hyprland
                    function onRawEvent(event) {
                        if (event.name === "activespecial") {
                            specialBar.isActive = event.data.split(",")[0] === "special:magic";
                        } else if (event.name === "activespecialv2") {
                            specialBar.isActive = event.data.split(",")[1] === "special:magic";
                        }
                    }
                }

                Shape {
                    anchors.centerIn: parent
                    width: 12
                    height: 12
                    preferredRendererType: Shape.CurveRenderer
                    antialiasing: true

                    ShapePath {
                        strokeColor: specialBar.dotColor
                        strokeWidth: 1.5
                        joinStyle: ShapePath.RoundJoin
                        fillColor: specialBar.isActive ? specialBar.dotColor : "transparent"
                        startX: 6
                        startY: 0.75
                        PathQuad { x: 11.25; y: 6; controlX: 7.31; controlY: 4.69 }
                        PathQuad { x: 6; y: 11.25; controlX: 7.31; controlY: 7.31 }
                        PathQuad { x: 0.75; y: 6; controlX: 4.69; controlY: 7.31 }
                        PathQuad { x: 6; y: 0.75; controlX: 4.69; controlY: 4.69 }
                    }
                }

                ClickArea {
                    id: specialArea
                    onClicked: Hyprland.dispatch('hl.dsp.workspace.toggle_special("magic")')
                }
            }

            Repeater {
                property int largestWorkspaceIndex: Math.max(0, ...Hyprland.workspaces.values.map(w => w.id))
                property int activeWorkspaceIndex: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 0
                property int workspaceCount: Math.max(largestWorkspaceIndex, activeWorkspaceIndex)
                model: workspaceCount

                Item {
                    id: wsBar
                    required property int index
                    property int wsId: index + 1
                    property bool isActive: Hyprland.focusedWorkspace?.id === wsId
                    readonly property color dotColor: wsArea.containsMouse ? Theme.colHov : Theme.colFg
                    implicitWidth: 24
                    Layout.fillHeight: true

                    Rectangle {
                        anchors.centerIn: parent
                        width: 10
                        height: 10
                        radius: width / 2
                        color: wsBar.isActive ? wsBar.dotColor : "transparent"
                        border.color: wsBar.dotColor
                        border.width: 1.5
                        antialiasing: true
                    }

                    ClickArea {
                        id: wsArea
                        onClicked: Hyprland.dispatch(`hl.dsp.focus({workspace = '${wsBar.wsId}'})`)
                    }
                }
            }
        }

        RowLayout {
            id: rightSide
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignRight
            spacing: 0

            BarModule {
                id: vpnBar
                card: vpnCard
                dimmed: !Network.vpnConnected

                Rectangle {
                    color: "transparent"
                    border.color: vpnBar.fgColor
                    border.width: 1.5
                    radius: 4
                    implicitWidth: vpnBadgeText.implicitWidth + 8
                    implicitHeight: vpnBadgeText.implicitHeight + 4
                    anchors.verticalCenter: parent.verticalCenter

                    UiText {
                        id: vpnBadgeText
                        anchors.centerIn: parent
                        text: "VPN"
                        color: vpnBar.fgColor
                        font.pixelSize: 10
                        font.weight: Font.ExtraBold
                    }
                }

                BarText {
                    visible: Network.vpnConnected && Network.vpnName.length > 0
                    width: Math.min(implicitWidth, 120)
                    text: Network.vpnName
                    elide: Text.ElideRight
                    color: vpnBar.fgColor
                }
            }

            BarModule {
                id: wifiBar
                card: wifiCard
                dimmed: !Network.wifiEnabled || !Network.wifiConnected

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: root.iconCapOffset
                    name: "wifi"
                    size: 16
                    strokeWidth: 2.0
                    cutColor: Theme.colBg
                    level: Network.wifiConnected ? Network.wifiSignal / 100 : 0
                    off: !Network.wifiEnabled
                    color: wifiBar.fgColor
                }

                BarText {
                    visible: Network.wifiConnected && Network.wifiSsid.length > 0
                    width: Math.min(implicitWidth, 160)
                    text: Network.wifiSsid
                    elide: Text.ElideRight
                    color: wifiBar.fgColor
                }
            }

            BarModule {
                id: btBar
                card: bluetoothCard
                dimmed: !BluetoothSvc.enabled

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: root.iconCapOffset
                    name: "bluetooth"
                    size: 16
                    strokeWidth: 2.0
                    cutColor: Theme.colBg
                    off: !BluetoothSvc.enabled
                    connected: BluetoothSvc.connected
                    color: btBar.fgColor
                }
            }

            BarModule {
                id: brightnessBar
                itemSpacing: 4
                onWheeled: delta => {
                    if (delta > 0)
                        Brightness.brightnessUp();
                    else
                        Brightness.brightnessDown();
                }

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: root.iconCapOffset
                    name: "brightness"
                    size: 16
                    strokeWidth: 2.0
                    cutColor: Theme.colBg
                    level: Brightness.brightnessPercent / 100
                    color: brightnessBar.fgColor
                }

                BarText {
                    width: Math.ceil(pctMetrics.width)
                    horizontalAlignment: Text.AlignRight
                    tnum: true
                    text: Brightness.brightnessPercent + "%"
                    color: brightnessBar.fgColor
                }
            }

            BarModule {
                id: volumeBar
                card: mixer
                itemSpacing: 4
                dimmed: Volume.volumeMuted
                onWheeled: delta => {
                    if (delta > 0)
                        Volume.volumeUp();
                    else
                        Volume.volumeDown();
                }

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: root.iconCapOffset
                    name: "volume"
                    size: 16
                    strokeWidth: 2.0
                    cutColor: Theme.colBg
                    level: Volume.volumeValue / 100
                    off: Volume.volumeMuted
                    color: volumeBar.fgColor
                }

                BarText {
                    width: Math.ceil(pctMetrics.width)
                    horizontalAlignment: Text.AlignRight
                    tnum: true
                    text: Volume.volumeValue + "%"
                    color: volumeBar.fgColor
                }
            }

            BarModule {
                id: batteryBar
                card: batteryCard
                itemSpacing: 4

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: root.iconCapOffset
                    name: "battery"
                    size: 16
                    strokeWidth: 2.0
                    cutColor: Theme.colBg
                    level: Battery.batteryValue / 100
                    charging: Battery.isCharging
                    low: Battery.batteryValue <= 20
                    color: batteryBar.fgColor
                }

                BarText {
                    width: Math.ceil(pctMetrics.width)
                    horizontalAlignment: Text.AlignRight
                    tnum: true
                    text: Battery.batteryValue + "%"
                    color: batteryBar.fgColor
                }
            }

            BarModule {
                id: powerBar
                card: powerCard

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: root.iconCapOffset
                    name: "power"
                    size: 16
                    strokeWidth: 2.0
                    cutColor: Theme.colBg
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
            text: Clock.time
            color: clockBar.fgColor
        }
    }

    ClockCard { id: clockCard; bar: root; anchorItem: clockBar }
    BluetoothCard { id: bluetoothCard; bar: root; anchorItem: btBar }
    VpnCard { id: vpnCard; bar: root; anchorItem: vpnBar }
    WifiCard { id: wifiCard; bar: root; anchorItem: wifiBar }
    BatteryCard { id: batteryCard; bar: root; anchorItem: batteryBar }
    PowerCard { id: powerCard; bar: root; anchorItem: powerBar }
    Mixer { id: mixer; bar: root; anchorItem: volumeBar }
}
