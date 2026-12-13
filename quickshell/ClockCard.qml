import QtQuick
import "./"

DropdownCard {
    id: root

    property int viewYear: Clock.year
    property int viewMonth: Clock.month
    readonly property bool isCurrentMonth: viewYear === Clock.year && viewMonth === Clock.month
    readonly property string monthTitle: Clock.months[viewMonth] + " " + viewYear
    readonly property var weeks: buildWeeks(viewYear, viewMonth, Clock.year, Clock.month, Clock.day)

    lastVi: 2

    onCardOpened: {
        Clock.update();
        goToday();
    }

    function goToday() {
        viewYear = Clock.year;
        viewMonth = Clock.month;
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
            rows.push({
                wk: isoWeek(mon),
                days: days
            });
        }
        return rows;
    }

    CardSection {
        card: root

        CardIconRow {
            card: root
            vi: 0

            Column {
                width: parent.width
                spacing: 4

                Row {
                    height: 26
                    spacing: 0

                    Text {
                        height: 26
                        verticalAlignment: Text.AlignVCenter
                        text: Clock.time
                        color: Theme.colFg
                        font {
                            family: Theme.fontFamily
                            pixelSize: 22
                            weight: Font.ExtraBold
                            features: ({ "tnum": 1 })
                        }
                    }

                    Text {
                        height: 26
                        verticalAlignment: Text.AlignVCenter
                        text: Clock.seconds
                        color: Theme.colSubtle
                        font {
                            family: Theme.fontFamily
                            pixelSize: 22
                            bold: true
                            features: ({ "tnum": 1 })
                        }
                    }
                }

                Text {
                    height: 16
                    verticalAlignment: Text.AlignVCenter
                    text: Clock.fullDate
                    color: Theme.colSubtle
                    font {
                        family: Theme.fontFamily
                        pixelSize: 12
                        weight: Font.Medium
                    }
                }
            }
        }
    }

    CardSection {
        card: root
        showDivider: true

        Item {
            width: root.cardW - 32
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
                        root.shiftMonth(steps > 0 ? -1 : 1);
                    }
                }
            }

            Column {
                id: calSecCol
                width: parent.width

                CardHeader {
                    card: root
                    text: root.monthTitle
                    vi: 1

                    HeaderButton {
                        visible: !root.isCurrentMonth
                        text: "Today"
                        onClicked: root.goToday()
                    }

                    HeaderButton {
                        text: "\uf053"
                        iconMode: true
                        onClicked: root.shiftMonth(-1)
                    }

                    HeaderButton {
                        text: "\uf054"
                        iconMode: true
                        onClicked: root.shiftMonth(1)
                    }
                }

                Column {
                    x: -4
                    width: root.cardW - 32 + 4
                    topPadding: 4
                    spacing: 2
                    opacity: root.lineOpacity(2)
                    transform: Translate {
                        y: root.lineShift(2)
                    }

                    readonly property real dayW: (width - 46) / 7

                    Row {
                        width: parent.width
                        height: 22

                        Item {
                            width: 46
                            height: 22
                        }

                        Repeater {
                            model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

                            Text {
                                required property string modelData
                                width: parent.parent.dayW
                                height: 22
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                text: modelData
                                color: Theme.colSubtle
                                font {
                                    family: Theme.fontFamily
                                    pixelSize: 12
                                    bold: true
                                }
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
                                width: 46
                                height: 30

                                Text {
                                    width: 32
                                    height: 30
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    text: wkRow.wkData ? String(wkRow.wkData.wk) : ""
                                    color: Theme.colMuted
                                    font {
                                        family: Theme.fontFamily
                                        pixelSize: 12
                                        weight: Font.Medium
                                        features: ({ "tnum": 1 })
                                    }
                                }
                            }

                            Repeater {
                                model: 7

                                Item {
                                    required property int index
                                    readonly property var dayData: wkRow.wkData ? wkRow.wkData.days[index] : null
                                    width: wkRow.parent.dayW
                                    height: 30

                                    Rectangle {
                                        visible: dayData ? dayData.today : false
                                        anchors.centerIn: parent
                                        width: 28
                                        height: 28
                                        radius: 14
                                        color: Theme.colHov
                                    }

                                    Text {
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
                                        font {
                                            family: Theme.fontFamily
                                            pixelSize: 12
                                            weight: dayData && dayData.today ? Font.ExtraBold : (dayData && dayData.other ? Font.Medium : Font.Bold)
                                            features: ({ "tnum": 1 })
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
        property bool iconMode: false
        signal clicked()

        width: iconMode ? 22 : Math.max(22, hbText.implicitWidth + 12)
        height: 22
        radius: 6
        color: hbArea.containsMouse ? Theme.colSurface : "transparent"

        Text {
            id: hbText
            anchors.centerIn: parent
            text: hb.text
            color: hbArea.containsMouse ? Theme.colFg : Theme.colSubtle
            font {
                family: Theme.fontFamily
                pixelSize: 12
                bold: !hb.iconMode
            }
        }

        MouseArea {
            id: hbArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: hb.clicked()
        }
    }
}
