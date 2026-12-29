import QtQuick
import qs.components
import qs.services

CardPage {
    id: root

    readonly property var awakeDurations: [30, 60, 120, 0]
    property var activeConfirm: null

    Binding {
        target: KeepAwakeService
        property: "needCountdown"
        value: root.shown
    }

    function clearConfirm() {
        if (activeConfirm) {
            activeConfirm.resetConfirm();
            activeConfirm = null;
        }
    }

    onCardOpened: clearConfirm()
    onCardClosed: clearConfirm()

    CardSection {
        CardIconRow {
            icon: "keep-awake"
            iconInteractive: true
            iconOff: !KeepAwakeService.active
            label: "Keep awake"
            value: KeepAwakeService.isTimed ? KeepAwakeService.remainingText : ""
            onIconClicked: KeepAwakeService.toggle()
        }

        CardSegmentedRow {
            labels: ["30m", "1h", "2h", "∞"]
            activeIndex: {
                if (!KeepAwakeService.active)
                    return -1;
                const idx = root.awakeDurations.indexOf(KeepAwakeService.durationMinutes);
                return idx >= 0 ? idx : 3;
            }
            onPicked: idx => KeepAwakeService.selectDuration(root.awakeDurations[idx])
        }
    }

    CardSection {
        showDivider: true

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
            if (!pr.confirming && root.activeConfirm === pr)
                root.activeConfirm = null;
        }
        onTriggered: {
            root.clearConfirm();
            root.close();
            pr.perform();
        }
    }
}
