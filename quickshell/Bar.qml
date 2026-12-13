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

    function closeActiveCard() {
        if (activeCard) {
            activeCard.close();
            activeCard = null;
        }
    }

    function toggleCard(card, anchor) {
        if (activeCard === card && card.isOpen) {
            card.close();
            activeCard = null;
        } else {
            if (activeCard && activeCard !== card)
                activeCard.close();
            activeCard = card;
            card.open(anchor);
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.closeActiveCard()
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
        font {
            family: Theme.fontFamily
            pixelSize: Theme.fontSize
            bold: true
            features: ({ "tnum": 1 })
        }
        text: "00:00"
    }

    TextMetrics {
        id: volIconMetrics
        font {
            family: Theme.fontFamily
            pixelSize: Theme.fontSize
            bold: true
        }
        text: "\uf028"
    }

    TextMetrics {
        id: btIconMetrics
        font {
            family: Theme.fontFamily
            pixelSize: Theme.fontSize
            bold: true
        }
        text: "\udb80\udcb1"
    }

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
                property bool hovered: false
                property color dotColor: hovered ? Theme.colHov : Theme.colFg
                implicitWidth: 24
                Layout.fillHeight: true

                Connections {
                    target: Hyprland
                    function onRawEvent(event) {
                        if (event.name === "activespecial") {
                            specialBar.isActive = event.data.split(",")[0] === "special:magic"
                        } else if (event.name === "activespecialv2") {
                            specialBar.isActive = event.data.split(",")[1] === "special:magic"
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

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Hyprland.dispatch('hl.dsp.workspace.toggle_special("magic")')
                    onEntered: specialBar.hovered = true
                    onExited: specialBar.hovered = false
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
                    property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1)
                    property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)
                    property bool hovered: false
                    property color dotColor: hovered ? Theme.colHov : Theme.colFg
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

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Hyprland.dispatch(`hl.dsp.focus({workspace = '${wsBar.wsId}'})`)
                        onEntered: wsBar.hovered = true
                        onExited: wsBar.hovered = false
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
                clickable: true
                active: vpnCard.isOpen
                dimmed: !Network.vpnConnected
                onClicked: root.toggleCard(vpnCard, vpnBar)

                Rectangle {
                    color: "transparent"
                    border.color: vpnBar.fgColor
                    border.width: 1.5
                    radius: 4
                    implicitWidth: vpnBadgeText.implicitWidth + 8
                    implicitHeight: vpnBadgeText.implicitHeight + 4
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        id: vpnBadgeText
                        anchors.centerIn: parent
                        text: "VPN"
                        color: vpnBar.fgColor
                        font {
                            family: Theme.fontFamily
                            pixelSize: 10
                            weight: Font.ExtraBold
                        }
                    }
                }

                Text {
                    visible: Network.vpnConnected && Network.vpnName.length > 0
                    width: Math.min(implicitWidth, 120)
                    anchors.verticalCenter: parent.verticalCenter
                    text: Network.vpnName
                    elide: Text.ElideRight
                    color: vpnBar.fgColor
                    font {
                        family: Theme.fontFamily
                        pixelSize: Theme.fontSize
                        bold: true
                    }
                }
            }

            BarModule {
                id: wifiBar
                clickable: true
                active: wifiCard.isOpen
                dimmed: !Network.wifiEnabled || !Network.wifiConnected
                onClicked: root.toggleCard(wifiCard, wifiBar)

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Network.wifiIcon
                    color: wifiBar.fgColor
                    font {
                        family: Theme.fontFamily
                        pixelSize: Theme.fontSize
                        bold: true
                    }
                }

                Text {
                    visible: Network.wifiConnected && Network.wifiSsid.length > 0
                    width: Math.min(implicitWidth, 160)
                    anchors.verticalCenter: parent.verticalCenter
                    text: Network.wifiSsid
                    elide: Text.ElideRight
                    color: wifiBar.fgColor
                    font {
                        family: Theme.fontFamily
                        pixelSize: Theme.fontSize
                        bold: true
                    }
                }
            }

            BarModule {
                id: btBar
                clickable: true
                active: bluetoothCard.isOpen
                dimmed: !BluetoothSvc.enabled
                onClicked: root.toggleCard(bluetoothCard, btBar)

                Item {
                    width: Math.ceil(btIconMetrics.width)
                    height: parent.height

                    Text {
                        anchors.centerIn: parent
                        text: BluetoothSvc.icon
                        color: btBar.fgColor
                        font {
                            family: Theme.fontFamily
                            pixelSize: Theme.fontSize
                            bold: true
                        }
                    }
                }
            }

            BarModule {
                id: brightnessBar
                clickable: false
                onWheeled: delta => {
                    if (delta > 0)
                        Brightness.brightnessUp();
                    else
                        Brightness.brightnessDown();
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Brightness.brightnessIcon
                    color: brightnessBar.fgColor
                    font {
                        family: Theme.fontFamily
                        pixelSize: Theme.fontSize
                        bold: true
                    }
                }

                Text {
                    width: Math.ceil(pctMetrics.width)
                    anchors.verticalCenter: parent.verticalCenter
                    text: Brightness.brightnessPercent + "%"
                    horizontalAlignment: Text.AlignLeft
                    color: brightnessBar.fgColor
                    font {
                        family: Theme.fontFamily
                        pixelSize: Theme.fontSize
                        bold: true
                        features: ({ "tnum": 1 })
                    }
                }
            }

            BarModule {
                id: volumeBar
                clickable: true
                active: mixer.isOpen
                dimmed: Volume.volumeMuted
                onClicked: root.toggleCard(mixer, volumeBar)
                onWheeled: delta => {
                    if (delta > 0)
                        Volume.volumeUp();
                    else
                        Volume.volumeDown();
                }

                Item {
                    width: Math.ceil(volIconMetrics.width)
                    height: parent.height

                    Text {
                        anchors.centerIn: parent
                        text: Volume.volumeIcon
                        color: volumeBar.fgColor
                        font {
                            family: Theme.fontFamily
                            pixelSize: Theme.fontSize
                            bold: true
                        }
                    }
                }

                Text {
                    width: Math.ceil(pctMetrics.width)
                    anchors.verticalCenter: parent.verticalCenter
                    text: Volume.volumeValue + "%"
                    horizontalAlignment: Text.AlignLeft
                    color: volumeBar.fgColor
                    font {
                        family: Theme.fontFamily
                        pixelSize: Theme.fontSize
                        bold: true
                        features: ({ "tnum": 1 })
                    }
                }
            }

            BarModule {
                id: batteryBar
                clickable: true
                active: batteryCard.isOpen
                onClicked: root.toggleCard(batteryCard, batteryBar)

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Battery.batteryIcon
                    color: batteryBar.fgColor
                    font {
                        family: Theme.fontFamily
                        pixelSize: Theme.fontSize
                        bold: true
                    }
                }

                Text {
                    width: Math.ceil(pctMetrics.width)
                    anchors.verticalCenter: parent.verticalCenter
                    text: Battery.batteryValue + "%"
                    horizontalAlignment: Text.AlignLeft
                    color: batteryBar.fgColor
                    font {
                        family: Theme.fontFamily
                        pixelSize: Theme.fontSize
                        bold: true
                        features: ({ "tnum": 1 })
                    }
                }
            }

            BarModule {
                id: powerBar
                clickable: true
                active: powerCard.isOpen
                onClicked: root.toggleCard(powerCard, powerBar)

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "\uf011"
                    color: powerBar.fgColor
                    font {
                        family: Theme.fontFamily
                        pixelSize: Theme.fontSize - 2
                    }
                }
            }
        }
    }

    Item {
        id: clockBar
        anchors.centerIn: parent
        width: Math.ceil(clockMetrics.width) + 16
        height: root.implicitHeight
        property bool hovered: clockArea.containsMouse
        property bool active: clockCard.isOpen
        readonly property color fgColor: (hovered || active) ? Theme.colHov : Theme.colFg

        Text {
            anchors.centerIn: parent
            text: Clock.time
            color: clockBar.fgColor
            font {
                family: Theme.fontFamily
                pixelSize: Theme.fontSize
                bold: true
                features: ({ "tnum": 1 })
            }
        }

        MouseArea {
            id: clockArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggleCard(clockCard, clockBar)
        }
    }

    ClockCard {
        id: clockCard
        bar: root
        anchorItem: clockBar
        onCardClosed: {
            if (root.activeCard === clockCard)
                root.activeCard = null;
        }
    }

    BluetoothCard {
        id: bluetoothCard
        bar: root
        anchorItem: btBar
        onCardClosed: {
            if (root.activeCard === bluetoothCard)
                root.activeCard = null;
        }
    }

    VpnCard {
        id: vpnCard
        bar: root
        anchorItem: vpnBar
        onCardClosed: {
            if (root.activeCard === vpnCard)
                root.activeCard = null;
        }
    }

    WifiCard {
        id: wifiCard
        bar: root
        anchorItem: wifiBar
        onCardClosed: {
            if (root.activeCard === wifiCard)
                root.activeCard = null;
        }
    }

    BatteryCard {
        id: batteryCard
        bar: root
        anchorItem: batteryBar
        onCardClosed: {
            if (root.activeCard === batteryCard)
                root.activeCard = null;
        }
    }

    PowerCard {
        id: powerCard
        bar: root
        anchorItem: powerBar
        onCardClosed: {
            if (root.activeCard === powerCard)
                root.activeCard = null;
        }
    }

    Mixer {
        id: mixer
        bar: root
        anchorItem: volumeBar
        onCardClosed: {
            if (root.activeCard === mixer)
                root.activeCard = null;
        }
    }
}
