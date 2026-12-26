import QtQuick
import qs
import qs.components
import qs.services

DropdownCard {
    id: root

    property var activeConfirm: null

    function clearConfirm() {
        if (activeConfirm) {
            activeConfirm.resetConfirm();
            activeConfirm = null;
        }
    }

    onCardOpened: clearConfirm()
    onCardClosed: clearConfirm()

    CardSection {
        CardHeader {
            text: "Keep awake"
        }

        CardIconRow {
            icon: "keep-awake"
            iconInteractive: true
            iconOff: !KeepAwakeService.active
            label: KeepAwakeService.active ? "Active" : "Off"
            value: KeepAwakeService.active ? KeepAwakeService.remainingText : ""
            onIconClicked: KeepAwakeService.toggle()
        }

        CardRow {
            height: Theme.buttonHeight + 6

            Rectangle {
                x: Theme.cardIconCol
                width: parent.width - Theme.cardIconCol
                height: parent.height
                radius: Theme.radiusLg
                color: Theme.colCrust

                Item {
                    id: awakeSeg
                    anchors.fill: parent
                    anchors.margins: 3
                    readonly property real btnW: (width - 12) / 4
                    readonly property real btnRadius: Theme.radiusLg - anchors.margins
                    readonly property int activeIdx: {
                        if (!KeepAwakeService.active)
                            return -1;
                        if (KeepAwakeService.durationMinutes === 30)
                            return 0;
                        if (KeepAwakeService.durationMinutes === 60)
                            return 1;
                        if (KeepAwakeService.durationMinutes === 120)
                            return 2;
                        return 3;
                    }
                    property int pillIdx: activeIdx >= 0 ? activeIdx : 0
                    property bool slidePill: false
                    property bool wasActive: activeIdx >= 0

                    onActiveIdxChanged: {
                        if (activeIdx >= 0) {
                            slidePill = wasActive;
                            pillIdx = activeIdx;
                        }
                        wasActive = activeIdx >= 0;
                    }

                    Rectangle {
                        x: awakeSeg.pillIdx * (awakeSeg.btnW + 4)
                        y: 0
                        width: awakeSeg.btnW
                        height: Theme.buttonHeight
                        radius: awakeSeg.btnRadius
                        color: Theme.colHov
                        opacity: awakeSeg.activeIdx >= 0 ? 1 : 0

                        Behavior on x {
                            enabled: awakeSeg.slidePill
                            NumberAnimation {
                                duration: 180
                                easing.type: Easing.OutCubic
                            }
                        }

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 140
                            }
                        }
                    }

                    Row {
                        anchors.fill: parent
                        spacing: 4

                        DurationBtn {
                            width: awakeSeg.btnW
                            radius: awakeSeg.btnRadius
                            label: "30m"
                            minutes: 30
                        }

                        DurationBtn {
                            width: awakeSeg.btnW
                            radius: awakeSeg.btnRadius
                            label: "1h"
                            minutes: 60
                        }

                        DurationBtn {
                            width: awakeSeg.btnW
                            radius: awakeSeg.btnRadius
                            label: "2h"
                            minutes: 120
                        }

                        DurationBtn {
                            width: awakeSeg.btnW
                            radius: awakeSeg.btnRadius
                            label: "∞"
                            minutes: 0
                        }
                    }
                }
            }
        }
    }

    CardSection {
        showDivider: true

        CardHeader {
            text: "Session"
        }

        Column {
            width: parent.width
            spacing: 2

            PowerRow {
                icon: "lock"
                label: "Lock"
                onPerform: PowerService.lock()
            }

            PowerRow {
                icon: "logout"
                label: "Log out"
                needsConfirm: true
                onPerform: PowerService.logout()
            }
        }
    }

    CardSection {
        showDivider: true

        CardHeader {
            text: "System"
        }

        Column {
            width: parent.width
            spacing: 2

            PowerRow {
                icon: "suspend"
                label: "Suspend"
                onPerform: PowerService.suspend()
            }

            PowerRow {
                icon: "reboot"
                label: "Reboot"
                needsConfirm: true
                onPerform: PowerService.reboot()
            }

            PowerRow {
                icon: "power"
                label: "Shut down"
                needsConfirm: true
                onPerform: PowerService.poweroff()
            }
        }
    }

    component PowerRow: CardActionRow {
        id: pr
        signal perform()

        onConfirmStarted: {
            if (root.activeConfirm && root.activeConfirm !== pr)
                root.activeConfirm.resetConfirm();
            root.activeConfirm = pr;
        }
        onConfirmingChanged: {
            if (!confirming && root.activeConfirm === pr)
                root.activeConfirm = null;
        }
        onTriggered: {
            root.clearConfirm();
            root.close();
            pr.perform();
        }
    }

    component DurationBtn: HoverSurface {
        id: db
        property string label: ""
        property int minutes: 0
        readonly property bool selected: KeepAwakeService.active && KeepAwakeService.durationMinutes === minutes

        height: Theme.buttonHeight
        showFill: !selected
        onClicked: KeepAwakeService.selectDuration(db.minutes)

        UiText {
            anchors.centerIn: parent
            text: db.label
            color: db.selected ? Theme.colBg : db.ink
            font.bold: true

            Behavior on color {
                ColorAnimation {
                    duration: 140
                }
            }
        }
    }
}
