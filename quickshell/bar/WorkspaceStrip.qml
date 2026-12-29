import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell.Hyprland
import qs
import qs.components

RowLayout {
    id: root

    spacing: 0

    Item {
        id: specialBar
        property var specialByMon: ({})
        readonly property string focusedMonName: Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
        readonly property bool isActive: {
            if (focusedMonName && Object.prototype.hasOwnProperty.call(specialByMon, focusedMonName))
                return specialByMon[focusedMonName];
            return Hyprland.focusedMonitor?.lastIpcObject?.specialWorkspace?.name === "special:magic";
        }
        readonly property color dotColor: specialArea.containsMouse ? Theme.colHov : Theme.colFg
        implicitWidth: 24
        Layout.fillHeight: true

        Connections {
            target: Hyprland
            function onRawEvent(event) {
                if (event.name === "activespecial") {
                    const parts = event.data.split(",");
                    const mon = parts[1] || specialBar.focusedMonName;
                    if (mon) {
                        const copy = Object.assign({}, specialBar.specialByMon);
                        copy[mon] = parts[0] === "special:magic";
                        specialBar.specialByMon = copy;
                    }
                } else if (event.name === "activespecialv2") {
                    const parts = event.data.split(",");
                    const mon = parts[2] || specialBar.focusedMonName;
                    if (mon) {
                        const copy = Object.assign({}, specialBar.specialByMon);
                        copy[mon] = parts[1] === "special:magic";
                        specialBar.specialByMon = copy;
                    }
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
        readonly property int largestWorkspaceIndex: Math.max(0, ...Hyprland.workspaces.values.map(w => w.id))
        readonly property int activeWorkspaceIndex: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 0
        model: Math.max(largestWorkspaceIndex, activeWorkspaceIndex)

        Item {
            id: wsBar
            required property int index
            readonly property int wsId: index + 1
            readonly property bool isActive: Hyprland.focusedWorkspace?.id === wsId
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
