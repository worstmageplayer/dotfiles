import QtQuick
import "./"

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
    radius: 3
    color: Theme.colSurface

    Rectangle {
        width: parent.width * Math.max(0, Math.min(1, root.value))
        height: parent.height
        radius: 3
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

    MouseArea {
        id: area
        anchors.fill: parent
        anchors.topMargin: -7
        anchors.bottomMargin: -7
        enabled: root.interactive
        hoverEnabled: root.interactive
        cursorShape: root.interactive ? Qt.SizeHorCursor : Qt.ArrowCursor
        property real wheelAcc: 0
        onPressed: mouse => root.moved(Math.max(0, Math.min(1, mouse.x / width)))
        onPositionChanged: mouse => {
            if (pressed)
                root.moved(Math.max(0, Math.min(1, mouse.x / width)));
        }
        onWheel: wheel => {
            wheelAcc += wheel.angleDelta.y;
            const steps = Math.trunc(wheelAcc / 120);
            if (steps !== 0) {
                wheelAcc -= steps * 120;
                root.wheeled(steps);
            }
        }
    }
}
