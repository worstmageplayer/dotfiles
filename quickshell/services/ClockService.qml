pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: root

    readonly property var weekdays: ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    readonly property var months: ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]

    property bool needSeconds: false
    property string time: ""
    property string seconds: ""
    property string fullDate: ""
    property int year: 2026
    property int month: 0
    property int day: 1

    onNeedSecondsChanged: update()

    function pad2(n) {
        return n < 10 ? "0" + n : String(n);
    }

    function _scheduleNext(d) {
        const ms = d.getMilliseconds();
        if (needSeconds) {
            tickTimer.interval = Math.max(50, 1000 - ms + 5);
        } else {
            const toMinute = (60 - d.getSeconds()) * 1000 - ms + 20;
            tickTimer.interval = Math.max(100, Math.min(15000, toMinute));
        }
        tickTimer.restart();
    }

    function update() {
        const d = new Date();
        const nextTime = pad2(d.getHours()) + ":" + pad2(d.getMinutes());
        const nextSeconds = ":" + pad2(d.getSeconds());
        const nextDate = weekdays[d.getDay()] + " " + d.getDate() + " " + months[d.getMonth()] + " " + d.getFullYear();
        const nextYear = d.getFullYear();
        const nextMonth = d.getMonth();
        const nextDay = d.getDate();

        if (root.time !== nextTime)
            root.time = nextTime;
        if (root.needSeconds && root.seconds !== nextSeconds)
            root.seconds = nextSeconds;
        if (root.fullDate !== nextDate)
            root.fullDate = nextDate;
        if (root.year !== nextYear)
            root.year = nextYear;
        if (root.month !== nextMonth)
            root.month = nextMonth;
        if (root.day !== nextDay)
            root.day = nextDay;

        _scheduleNext(d);
    }

    Component.onCompleted: update()

    Timer {
        id: tickTimer
        interval: 1000
        repeat: false
        onTriggered: root.update()
    }
}
