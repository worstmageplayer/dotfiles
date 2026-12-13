// https://quickshell.org/docs/v0.3.0/types/
import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes

import "./"

PanelWindow {
    id: root

    anchors { top: true; left: true; right: true; }
    implicitHeight: 28
    color: Theme.colBg

    MouseArea {
        anchors.fill: parent
        onClicked: mixer.close()
    }

    // Fixed slot width for icon + percentage modules so width changes never shift neighbors.
    TextMetrics {
        id: moduleMetrics
        font {
            family: Theme.fontFamily
            pixelSize: Theme.fontSize
            bold: true
        }
        text: "󰁹 100%"
    }

    // Left and right sides only; the clock is a sibling below,
    // pinned to the true middle of the bar.
    RowLayout {
        anchors { fill: parent; margins: 2 }
        spacing: 16

        RowLayout {
            id: leftSide
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 4
            spacing: 0
            // Special workspace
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
                    anchors { fill: parent }
                    hoverEnabled: true
                    onClicked: Hyprland.dispatch('hl.dsp.workspace.toggle_special("magic")')
                    onEntered: specialBar.hovered = true
                    onExited: specialBar.hovered = false
                }
            }

            // Workspaces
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
                        anchors { fill: parent }
                        hoverEnabled: true
                        onClicked: Hyprland.dispatch(`hl.dsp.focus({workspace = '${wsBar.wsId}'})`)
                        onEntered: wsBar.hovered = true
                        onExited: wsBar.hovered = false
                    }
                }
            }
        }

        RowLayout {
            id: rightSide
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.rightMargin: 4
            Layout.alignment: Qt.AlignRight
            spacing: 16
            // VPN
            RowLayout {
                id: vpnBar
                visible: Network.vpnConnected
                spacing: 6
                Layout.alignment: Qt.AlignVCenter

                Rectangle {
                    color: "transparent"
                    border.color: Theme.colFg
                    border.width: 1.5
                    radius: 4
                    implicitWidth: vpnBadgeText.implicitWidth + 8
                    implicitHeight: vpnBadgeText.implicitHeight + 2
                    Layout.alignment: Qt.AlignVCenter

                    Text {
                        id: vpnBadgeText
                        anchors.centerIn: parent
                        text: "VPN"
                        color: Theme.colFg
                        font {
                            family: Theme.fontFamily
                            pixelSize: Theme.fontSize - 6
                            bold: true
                        }
                    }
                }

                Text {
                    text: Network.vpnName
                    color: Theme.colFg
                    verticalAlignment: Text.AlignVCenter
                    Layout.alignment: Qt.AlignVCenter
                    font {
                        family: Theme.fontFamily
                        pixelSize: Theme.fontSize
                        bold: true
                    }
                }
            }

            // Wi-Fi
            Text {
                id: wifiBar
                text: Network.wifiText
                color: Theme.colFg
                verticalAlignment: Text.AlignVCenter
                font {
                    family: Theme.fontFamily
                    pixelSize: Theme.fontSize
                    bold: true
                }
            }

            // Brightness
            Text {
                id: brightnessBar
                Layout.preferredWidth: Math.ceil(moduleMetrics.width)
                text: Brightness.brightnessText
                color: Theme.colFg
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font {
                    family: Theme.fontFamily
                    pixelSize: Theme.fontSize
                    bold: true
                }

                MouseArea {
                    anchors { fill: parent }
                    onWheel: (event) => {
                        if (event.angleDelta.y > 0) {
                            Brightness.brightnessUp()
                        } else {
                            Brightness.brightnessDown()
                        }
                    }
                }
            }

            // Volume
            Text {
                id: volumeBar
                Layout.preferredWidth: Math.ceil(moduleMetrics.width)
                text: Volume.volumeText
                color: Theme.colFg
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font {
                    family: Theme.fontFamily
                    pixelSize: Theme.fontSize
                    bold: true
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onWheel: (event) => {
                        if (event.angleDelta.y > 0) {
                            Volume.volumeUp()
                        } else {
                            Volume.volumeDown()
                        }
                    }
                    onClicked: mixer.toggle()
                    onEntered: volumeBar.color = Theme.colHov
                    onExited: volumeBar.color = Theme.colFg
                }
            }

            // Battery
            Text {
                id: batteryBar
                Layout.preferredWidth: Math.ceil(moduleMetrics.width)
                property bool hovered: false
                text: (Battery.mouseBatteryText && hovered) ? Battery.mouseBatteryText : Battery.batteryText
                color: Theme.colFg
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font {
                    family: Theme.fontFamily
                    pixelSize: Theme.fontSize
                    bold: true
                }

                MouseArea  {
                    anchors { fill: parent }
                    hoverEnabled: true
                    onEntered: {
                        batteryBar.hovered = true
                    }
                    onExited: {
                        batteryBar.hovered = false
                    }
                }
            }

            Text {
                id: powerBar
                text: ""
                color: Theme.colFg
                verticalAlignment: Text.AlignVCenter
                font {
                    family: Theme.fontFamily
                    pixelSize: Theme.fontSize - 2
                }
                MouseArea {
                    anchors { fill: parent }
                    hoverEnabled: true
                    onClicked: {
                        Power.suspend()
                    }
                    onEntered: {
                        powerBar.color = Theme.colHov
                    }
                    onExited: {
                        powerBar.color = Theme.colFg
                    }
                }
            }

        }
    }

    Mixer {
        id: mixer
        bar: root
        anchorItem: volumeBar
    }

    // Clock: direct child of the bar, so centerIn is legal here.
    Text {
        id: clockBar
        property int formatIndex: 0

        text: {
            if (formatIndex === 0) return Clock.time
            if (formatIndex === 1) return Clock.date
            return Clock.day
        }
        anchors { centerIn: parent }
        color: Theme.colFg
        font {
            family: Theme.fontFamily
            pixelSize: Theme.fontSize
            bold: true
        }
        MouseArea {
            anchors { fill: parent }
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (mouse) => {
                Clock.clockUpdate()
                if (mouse.button == Qt.LeftButton)
                clockBar.formatIndex = (clockBar.formatIndex + 1) % 3;
                else
                clockBar.formatIndex = (clockBar.formatIndex + 2) % 3;
            }
            onEntered: clockBar.color = Theme.colHov
            onExited: clockBar.color = Theme.colFg
        }
    }
}
