import QtQuick
import qs
import qs.components
import qs.services

DropdownCard {
    id: root

    property int viewYear: ClockService.year
    property int viewMonth: ClockService.month
    readonly property bool isCurrentMonth: viewYear === ClockService.year && viewMonth === ClockService.month
    readonly property string monthTitle: ClockService.months[viewMonth] + " " + viewYear
    readonly property var weeks: buildWeeks(viewYear, viewMonth, ClockService.year, ClockService.month, ClockService.day)

    onCardOpened: {
        ClockService.update();
        goToday();
    }

    function goToday() {
        viewYear = ClockService.year;
        viewMonth = ClockService.month;
    }

    function shiftMonth(delta) {
        let m = viewMonth + delta;
        let y = viewYear;
        while (m < 0) {
            m += 12;
            y -= 1;
        }
        while (m > 11) {
            m -= 12;
            y += 1;
        }
        viewYear = y;
        viewMonth = m;
    }

    function isoWeek(d) {
        const tmp = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
        const dayNum = tmp.getUTCDay() || 7;
        tmp.setUTCDate(tmp.getUTCDate() + 4 - dayNum);
        const yearStart = new Date(Date.UTC(tmp.getUTCFullYear(), 0, 1));
        return Math.ceil((((tmp - yearStart) / 86400000) + 1) / 7);
    }

    function buildWeeks(y, m, ty, tm, td) {
        const first = new Date(y, m, 1);
        const offset = (first.getDay() + 6) % 7;
        const start = new Date(y, m, 1 - offset);
        const rows = [];
        for (let r = 0; r < 6; r++) {
            const mon = new Date(start.getFullYear(), start.getMonth(), start.getDate() + r * 7);
            const days = [];
            for (let c = 0; c < 7; c++) {
                const cur = new Date(mon.getFullYear(), mon.getMonth(), mon.getDate() + c);
                days.push({
                    num: cur.getDate(),
                    other: cur.getMonth() !== m,
                    weekend: c >= 5,
                    today: cur.getFullYear() === ty && cur.getMonth() === tm && cur.getDate() === td
                });
            }
            rows.push({ wk: isoWeek(mon), days: days });
        }
        return rows;
    }

    CardSection {
        CardIconRow {
            vi: 0

            Column {
                width: parent.width
                spacing: 4

                Row {
                    height: 26
                    spacing: 0

                    UiText {
                        height: 26
                        verticalAlignment: Text.AlignVCenter
                        text: ClockService.time
                        font.pixelSize: Theme.clockSize
                        font.weight: Font.ExtraBold
                        tnum: true
                    }

                    UiText {
                        height: 26
                        verticalAlignment: Text.AlignVCenter
                        text: ClockService.seconds
                        color: Theme.colSubtle
                        font.pixelSize: Theme.clockSize
                        font.bold: true
                        tnum: true
                    }
                }

                UiText {
                    height: 16
                    verticalAlignment: Text.AlignVCenter
                    text: ClockService.fullDate
                    color: Theme.colSubtle
                    font.weight: Font.Medium
                }
            }
        }
    }

    CardSection {
        showDivider: true

        Item {
            width: parent.width
            height: calSecCol.implicitHeight

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                property real wheelAcc: 0
                onWheel: wheel => {
                    wheelAcc += wheel.angleDelta.y;
                    const steps = Math.trunc(wheelAcc / 120);
                    if (steps !== 0) {
                        wheelAcc -= steps * 120;
                        root.shiftMonth(-steps);
                    }
                }
            }

            Column {
                id: calSecCol
                width: parent.width

                CardHeader {
                    text: root.monthTitle
                    vi: 1

                    HeaderButton {
                        visible: !root.isCurrentMonth
                        text: "Today"
                        onClicked: root.goToday()
                    }

                    HeaderButton {
                        icon: "chevron-left"
                        onClicked: root.shiftMonth(-1)
                    }

                    HeaderButton {
                        icon: "chevron-right"
                        onClicked: root.shiftMonth(1)
                    }
                }

                CardRow {
                    vi: 2
                    height: calGrid.implicitHeight

                    Column {
                        id: calGrid
                        x: -4
                        width: parent.width + 4
                        topPadding: 4
                        spacing: 2
                        readonly property real dayW: (width - (Theme.cardIconCol + 4)) / 7

                        Row {
                            width: parent.width
                            height: 22

                            Item {
                                width: Theme.cardIconCol + 4
                                height: 22
                            }

                            Repeater {
                                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

                                UiText {
                                    required property string modelData
                                    width: calGrid.dayW
                                    height: 22
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    text: modelData
                                    color: Theme.colSubtle
                                    font.bold: true
                                }
                            }
                        }

                        Repeater {
                            model: 6

                            Row {
                                id: wkRow
                                required property int index
                                readonly property var wkData: root.weeks[index]
                                width: parent.width
                                height: 30

                                Item {
                                    width: Theme.cardIconCol + 4
                                    height: 30

                                    UiText {
                                        width: 32
                                        height: 30
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        text: wkRow.wkData ? String(wkRow.wkData.wk) : ""
                                        color: Theme.colMuted
                                        font.weight: Font.Medium
                                        tnum: true
                                    }
                                }

                                Repeater {
                                    model: 7

                                    Item {
                                        required property int index
                                        readonly property var dayData: wkRow.wkData ? wkRow.wkData.days[index] : null
                                        width: calGrid.dayW
                                        height: 30

                                        Rectangle {
                                            visible: dayData ? dayData.today : false
                                            anchors.centerIn: parent
                                            width: 28
                                            height: 28
                                            radius: 14
                                            color: Theme.colHov
                                        }

                                        UiText {
                                            anchors.centerIn: parent
                                            text: dayData ? String(dayData.num) : ""
                                            color: {
                                                if (!dayData)
                                                    return Theme.colFg;
                                                if (dayData.today)
                                                    return Theme.colBg;
                                                if (dayData.other)
                                                    return Theme.colMuted;
                                                if (dayData.weekend)
                                                    return Theme.colText2;
                                                return Theme.colFg;
                                            }
                                            font.weight: dayData && dayData.today ? Font.ExtraBold : (dayData && dayData.other ? Font.Medium : Font.Bold)
                                            tnum: true
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    component HeaderButton: Rectangle {
        id: hb
        property string text: ""
        property string icon: ""
        signal clicked()

        width: icon.length > 0 ? 22 : Math.max(22, hbText.implicitWidth + 12)
        height: 22
        radius: Theme.radiusSm
        color: hbArea.containsMouse ? Theme.colSurface : "transparent"

        UiText {
            id: hbText
            visible: hb.icon.length === 0
            anchors.centerIn: parent
            text: hb.text
            color: hbArea.containsMouse ? Theme.colFg : Theme.colSubtle
            font.bold: true
        }

        Icon {
            id: hbIcon
            visible: hb.icon.length > 0
            anchors.centerIn: parent
            name: hb.icon
            size: Theme.iconListSize
            strokeWidth: Theme.iconListStroke
            color: hbArea.containsMouse ? Theme.colFg : Theme.colSubtle
        }

        ClickArea {
            id: hbArea
            onClicked: {
                hbIcon.trigger();
                hb.clicked();
            }
        }
    }
}
