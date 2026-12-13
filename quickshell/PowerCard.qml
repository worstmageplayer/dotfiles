import QtQuick
import "./"

DropdownCard {
    id: root

    lastVi: 6

    function clearConfirms(exceptRow) {
        if (logoutRow !== exceptRow)
            logoutRow.resetConfirm();
        if (rebootRow !== exceptRow)
            rebootRow.resetConfirm();
        if (shutdownRow !== exceptRow)
            shutdownRow.resetConfirm();
    }

    onCardOpened: clearConfirms(null)
    onCardClosed: clearConfirms(null)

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

            CardActionRow {
                card: root
                vi: 1
                icon: "\udb80\udf3e"
                label: "Lock"
                onTriggered: {
                    root.close();
                    Power.lock();
                }
            }

            CardActionRow {
                id: logoutRow
                card: root
                vi: 2
                icon: "\udb80\udf43"
                label: "Log out"
                confirmLabel: "Click again to log out"
                needsConfirm: true
                onConfirmStarted: root.clearConfirms(logoutRow)
                onTriggered: {
                    root.close();
                    Power.logout();
                }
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

            CardActionRow {
                card: root
                vi: 4
                icon: "\udb82\udd04"
                label: "Suspend"
                onTriggered: {
                    root.close();
                    Power.suspend();
                }
            }

            CardActionRow {
                id: rebootRow
                card: root
                vi: 5
                icon: "\udb81\udf09"
                label: "Reboot"
                confirmLabel: "Click again to reboot"
                needsConfirm: true
                onConfirmStarted: root.clearConfirms(rebootRow)
                onTriggered: {
                    root.close();
                    Power.reboot();
                }
            }

            CardActionRow {
                id: shutdownRow
                card: root
                vi: 6
                icon: "\uf011"
                label: "Shut down"
                confirmLabel: "Click again to shut down"
                needsConfirm: true
                onConfirmStarted: root.clearConfirms(shutdownRow)
                onTriggered: {
                    root.close();
                    Power.poweroff();
                }
            }
        }
    }
}
