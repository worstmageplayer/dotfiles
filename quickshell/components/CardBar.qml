import QtQuick
import qs

Rectangle {
    id: root

    property real value: 0
    property bool muted: false
    property bool low: false
    property bool interactive: false
    signal moved(real value)
    signal wheeled(int steps)

    readonly property bool hovered: area.containsMouse || area.pressed

    width: parent ? parent.width : 0
    height: 6
    radius: height / 2
    color: Theme.colSurface

    Rectangle {
        width: parent.width * Math.max(0, Math.min(1, root.value))
        height: parent.height
        radius: height / 2
        color: {
            if (root.muted)
                return root.interactive && root.hovered ? Theme.colSubtle : Theme.colMuted;
            if (root.low)
                return Theme.colRed;
            return root.interactive && root.hovered ? Theme.fillHover : Theme.colHov;
        }
        Behavior on color {
            ColorAnimation {
                duration: 150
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
        onPressed: mouse => root.moved(Math.max(0, Math.min(1, mouse.x / width)))
        onPositionChanged: mouse => {
            if (pressed)
                root.moved(Math.max(0, Math.min(1, mouse.x / width)));
        }
        onStepped: steps => root.wheeled(steps)
    }
}
