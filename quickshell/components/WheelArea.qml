import QtQuick

MouseArea {
    id: root

    property real wheelAcc: 0
    signal stepped(int steps)

    anchors.fill: parent
    preventStealing: true
    onWheel: wheel => {
        wheelAcc += wheel.angleDelta.y;
        const steps = Math.trunc(wheelAcc / 120);
        if (steps !== 0) {
            wheelAcc -= steps * 120;
            root.stepped(steps);
        }
    }
}
