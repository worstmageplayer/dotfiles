import QtQuick
import qs

Item {
    id: root

    property real value: 0
    property bool muted: false
    property bool low: false
    property bool charging: false
    property bool interactive: false
    signal moved(real value)
    signal wheeled(int steps)

    readonly property bool hovered: area.containsMouse || area.pressed
    readonly property real clamped: Math.max(0, Math.min(1, value))
    readonly property real handleW: hovered ? 4 : 3
    readonly property real handleH: hovered ? 16 : 14
    readonly property real splitGap: 3
    readonly property real handleX: width > 0 ? Math.max(handleW / 2, Math.min(width - handleW / 2, width * clamped)) : 0

    width: parent ? parent.width : 0
    height: interactive ? 8 : 5

    // Read-only meter (e.g. Battery)
    Rectangle {
        visible: !root.interactive
        anchors.fill: parent
        radius: height / 2
        color: Theme.colSurface

        Rectangle {
            width: parent.width * root.clamped
            height: parent.height
            radius: height / 2
            color: {
                if (root.low)
                    return Theme.colRed;
                if (root.charging)
                    return Theme.colGreen;
                return Theme.colText2;
            }
            Behavior on color {
                ColorAnimation {
                    duration: 150
                }
            }
        }
    }

    // Interactive slider (Variant F: split-track inside recessed slot)
    Rectangle {
        visible: root.interactive
        anchors.fill: parent
        radius: height / 2
        color: Theme.colCrust
        border.width: 1
        border.color: Theme.colSurface
    }

    Rectangle {
        visible: root.interactive && width > 0
        x: 1
        y: 1
        width: Math.max(0, root.handleX - handle.width / 2 - root.splitGap - 1)
        height: parent.height - 2
        topLeftRadius: height / 2
        bottomLeftRadius: height / 2
        topRightRadius: 0
        bottomRightRadius: 0
        color: {
            if (root.muted)
                return root.hovered ? Theme.colSubtle : Theme.colMuted;
            return root.hovered ? Theme.fillHover : Theme.colHov;
        }
        Behavior on color {
            ColorAnimation {
                duration: 140
            }
        }
    }

    // Symmetric cutout around the vertical handle
    Rectangle {
        visible: root.interactive
        x: root.handleX - width / 2
        anchors.verticalCenter: parent.verticalCenter
        width: handle.width + root.splitGap * 2
        height: handle.height + 4
        radius: 3
        color: Theme.colBg
    }

    // Vertical pill handle
    Rectangle {
        id: handle
        visible: root.interactive
        x: root.handleX - width / 2
        anchors.verticalCenter: parent.verticalCenter
        width: root.handleW
        height: root.handleH
        radius: width / 2
        color: {
            if (root.muted)
                return Theme.colSubtle;
            return root.hovered ? Theme.colFg : Theme.colHov;
        }

        Behavior on width {
            NumberAnimation {
                duration: 100
            }
        }
        Behavior on height {
            NumberAnimation {
                duration: 100
            }
        }
        Behavior on color {
            ColorAnimation {
                duration: 120
            }
        }
    }

    WheelArea {
        id: area
        anchors.topMargin: -7
        anchors.bottomMargin: -7
        enabled: root.interactive
        hoverEnabled: root.interactive
        cursorShape: root.interactive ? Qt.SizeHorCursor : Qt.ArrowCursor
        onPressed: mouse => root.moved(width > 0 ? Math.max(0, Math.min(1, mouse.x / width)) : 0)
        onPositionChanged: mouse => {
            if (area.pressed)
                root.moved(width > 0 ? Math.max(0, Math.min(1, mouse.x / width)) : 0);
        }
        onStepped: steps => root.wheeled(steps)
    }
}
