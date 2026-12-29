pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property bool active: false
    property int durationMinutes: 0
    property double endTimeMs: 0
    property int remainingSeconds: 0
    property bool needCountdown: false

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

    function _sync() {
        if (!isTimed) {
            tickTimer.stop();
            return;
        }
        const remMs = endTimeMs - Date.now();
        if (remMs <= 0) {
            disable();
            return;
        }
        const remSec = Math.ceil(remMs / 1000);
        if (remSec !== remainingSeconds)
            remainingSeconds = remSec;
        if (needCountdown) {
            const msToNextSec = remMs % 1000;
            tickTimer.interval = msToNextSec > 50 ? msToNextSec : 1000;
        } else {
            tickTimer.interval = Math.min(15000, Math.max(100, remMs));
        }
        tickTimer.restart();
    }

    function enable(minutes) {
        const mins = minutes > 0 ? Math.round(minutes) : 0;
        durationMinutes = mins;
        endTimeMs = mins > 0 ? Date.now() + mins * 60000 : 0;
        remainingSeconds = mins * 60;
        active = true;
        _sync();
    }

    function disable() {
        tickTimer.stop();
        active = false;
        durationMinutes = 0;
        endTimeMs = 0;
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

    onNeedCountdownChanged: {
        if (isTimed)
            _sync();
    }

    Timer {
        id: tickTimer
        repeat: false
        onTriggered: root._sync()
    }
}
