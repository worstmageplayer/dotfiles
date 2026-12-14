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
}
