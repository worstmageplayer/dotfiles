import QtQuick
import qs
import qs.components
import qs.services

CardPage {
    id: root

    group: "center"

    property int viewYear: ClockService.year
    property int viewMonth: ClockService.month
    readonly property bool isCurrentMonth: viewYear === ClockService.year && viewMonth === ClockService.month
    readonly property string monthTitle: ClockService.months[viewMonth] + " " + viewYear
    readonly property var weeks: buildWeeks(viewYear, viewMonth, ClockService.year, ClockService.month, ClockService.day)

    onCardOpened: {
        ClockService.update();
        goToday();
    }

    Binding {
        target: ClockService
        property: "needSeconds"
        value: root.shown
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

            WheelArea {
                acceptedButtons: Qt.NoButton
                onStepped: steps => root.shiftMonth(-steps)
            }

            Column {
                id: calSecCol
                width: parent.width

                CardHeader {
                    text: root.monthTitle

                    HeaderButton {
                        visible: !root.isCurrentMonth
                        text: "Today"
                        onActivated: root.goToday()
                    }

                    HeaderButton {
                        icon: "chevron-left"
                        onActivated: root.shiftMonth(-1)
                    }

                    HeaderButton {
                        icon: "chevron-right"
                        onActivated: root.shiftMonth(1)
                    }
                }

                CardRow {
                    height: calGrid.implicitHeight

                    Column {
                        id: calGrid
                        readonly property real labelW: Theme.cardIconCol + Theme.cardBleed
                        readonly property real dayW: (width - labelW) / 7
                        x: -Theme.cardBleed
                        width: parent.width + Theme.cardBleed
                        topPadding: 4
                        spacing: 2

                        Row {
                            width: parent.width
                            height: Theme.controlHeight

                            Item {
                                width: calGrid.labelW
                                height: Theme.controlHeight
                            }

                            Repeater {
                                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

                                UiText {
                                    required property string modelData
                                    width: calGrid.dayW
                                    height: Theme.controlHeight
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
                                height: Theme.rowHeight

                                Item {
                                    width: calGrid.labelW
                                    height: Theme.rowHeight

                                    UiText {
                                        width: Theme.cardTile
                                        height: Theme.rowHeight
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
                                        height: Theme.rowHeight

                                        Rectangle {
                                            visible: dayData ? dayData.today : false
                                            anchors.centerIn: parent
                                            width: Theme.buttonHeight
                                            height: Theme.buttonHeight
                                            radius: width / 2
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

    component HeaderButton: HoverSurface {
        id: hb
        property string text: ""
        property string icon: ""
        signal activated()

        width: icon.length > 0 ? Theme.controlHeight : Math.max(Theme.controlHeight, hbText.implicitWidth + 12)
        height: Theme.controlHeight
        radius: Theme.radiusSm
        restInk: Theme.colSubtle
        onClicked: {
            hbIcon.trigger();
            hb.activated();
        }

        UiText {
            id: hbText
            visible: hb.icon.length === 0
            anchors.centerIn: parent
            text: hb.text
            color: hb.ink
            font.bold: true
        }

        Icon {
            id: hbIcon
            visible: hb.icon.length > 0
            anchors.centerIn: parent
            name: hb.icon
            size: Theme.iconListSize
            strokeWidth: Theme.iconListStroke
            cutColor: hb.backdrop
            color: hb.ink
        }
    }
}
