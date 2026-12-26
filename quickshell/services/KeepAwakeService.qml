pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property bool active: false
    property int durationMinutes: 0
    property int remainingSeconds: 0

    readonly property bool isTimed: active && durationMinutes > 0

    readonly property string remainingText: {
        if (!active)
            return "off";
        if (durationMinutes <= 0)
            return "indefinite";
        const s = Math.max(0, remainingSeconds);
        const h = Math.floor(s / 3600);
        const m = Math.floor((s % 3600) / 60);
        const sec = s % 60;
        if (h > 0)
            return m > 0 ? (h + "h " + m + "m") : (h + "h");
        if (m > 0)
            return m + "m " + (sec < 10 ? "0" : "") + sec + "s";
        return sec + "s";
    }

    function enable(minutes) {
        const mins = minutes > 0 ? Math.round(minutes) : 0;
        durationMinutes = mins;
        remainingSeconds = mins * 60;
        active = true;
    }

    function disable() {
        active = false;
        durationMinutes = 0;
        remainingSeconds = 0;
    }

    function toggle() {
        if (active)
            disable();
        else
            enable(0);
    }

    function selectDuration(minutes) {
        const mins = minutes > 0 ? Math.round(minutes) : 0;
        if (active && durationMinutes === mins) {
            disable();
            return;
        }
        enable(mins);
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.isTimed
        onTriggered: {
            if (root.remainingSeconds <= 1)
                root.disable();
            else
                root.remainingSeconds -= 1;
        }
    }
}
