import QtQuick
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
            text: "Session"
            vi: 0
        }

        Column {
            width: parent.width
            spacing: 2

            PowerRow {
                vi: 1
                icon: "lock"
                label: "Lock"
                onPerform: PowerService.lock()
            }

            PowerRow {
                vi: 2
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
            vi: 3
        }

        Column {
            width: parent.width
            spacing: 2

            PowerRow {
                vi: 4
                icon: "suspend"
                label: "Suspend"
                onPerform: PowerService.suspend()
            }

            PowerRow {
                vi: 5
                icon: "reboot"
                label: "Reboot"
                needsConfirm: true
                onPerform: PowerService.reboot()
            }

            PowerRow {
                vi: 6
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
}
