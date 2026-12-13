import QtQuick
import "./"

DropdownCard {
    id: root

    property var activeConfirm: null
    lastVi: 6

    function clearConfirm() {
        if (activeConfirm) {
            activeConfirm.resetConfirm();
            activeConfirm = null;
        }
    }

    onCardOpened: clearConfirm()
    onCardClosed: clearConfirm()

    CardSection {
        card: root

        CardHeader {
            card: root
            text: "Session"
            vi: 0
        }

        Column {
            width: root.cardW - 32
            spacing: 2

            PowerRow {
                vi: 1
                icon: "\udb80\udf3e"
                label: "Lock"
                onPerform: Power.lock()
            }

            PowerRow {
                vi: 2
                icon: "\udb80\udf43"
                label: "Log out"
                needsConfirm: true
                onPerform: Power.logout()
            }
        }
    }

    CardSection {
        card: root
        showDivider: true

        CardHeader {
            card: root
            text: "System"
            vi: 3
        }

        Column {
            width: root.cardW - 32
            spacing: 2

            PowerRow {
                vi: 4
                icon: "\udb82\udd04"
                label: "Suspend"
                onPerform: Power.suspend()
            }

            PowerRow {
                vi: 5
                icon: "\udb81\udf09"
                label: "Reboot"
                needsConfirm: true
                onPerform: Power.reboot()
            }

            PowerRow {
                vi: 6
                icon: "\uf011"
                label: "Shut down"
                needsConfirm: true
                onPerform: Power.poweroff()
            }
        }
    }

    component PowerRow: CardActionRow {
        id: pr
        signal perform()

        card: root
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
}
