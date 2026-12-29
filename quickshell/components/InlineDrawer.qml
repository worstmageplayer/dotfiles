import QtQuick
import qs

Item {
    id: root

    property bool open: false
    property real contentHeight: 0

    readonly property var revealHost: root
    property bool revealed: open
    property real revealClock: 0
    property bool revealRunning: false
    property real openP: open ? 1 : 0

    width: parent ? parent.width : 0
    height: contentHeight * openP
    clip: true
    enabled: root.open
    visible: open || openP > 0.005
    opacity: open ? 1 : 0

    function clamp01(v) {
        return Math.max(0, Math.min(1, v));
    }

    function revealOf(item) {
        if (revealed)
            return 1;
        if (!item.parent)
            return 0;
        const y = item.parent.mapToItem(root, 0, item.y).y;
        return clamp01((revealClock - Math.max(0, y) * Theme.revealPerPx) / Theme.revealFade);
    }

    onOpenChanged: {
        if (open) {
            revealClock = 0;
            revealed = false;
            revealRunning = true;
        } else {
            revealRunning = false;
        }
    }

    FrameAnimation {
        running: root.revealRunning
        onTriggered: {
            const dt = Math.min(0.05, Math.max(0, frameTime));
            root.revealClock += dt;
            const span = Math.max(root.contentHeight, root.height);
            if (root.revealClock > 0.04 + Theme.revealFade + span * Theme.revealPerPx) {
                root.revealed = true;
                root.revealRunning = false;
            }
        }
    }

    Behavior on openP {
        NumberAnimation {
            duration: 220
            easing.type: Easing.OutCubic
        }
    }

    Behavior on opacity {
        enabled: !root.open
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }
}
