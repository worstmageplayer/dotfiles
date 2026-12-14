pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: root

    readonly property var weekdays: ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    readonly property var months: ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]

    property string time: ""
    property string seconds: ""
    property string fullDate: ""
    property int year: 2026
    property int month: 0
    property int day: 1

    function pad2(n) {
        return n < 10 ? "0" + n : String(n);
    }

    function update() {
        const d = new Date();
        root.time = pad2(d.getHours()) + ":" + pad2(d.getMinutes());
        root.seconds = ":" + pad2(d.getSeconds());
        root.fullDate = weekdays[d.getDay()] + " " + d.getDate() + " " + months[d.getMonth()] + " " + d.getFullYear();
        root.year = d.getFullYear();
        root.month = d.getMonth();
        root.day = d.getDate();
    }

    Component.onCompleted: update()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.update()
    }
}
