import QtQuick
import qs
import qs.components
import qs.services

DropdownCard {
    id: root

    CardSection {
        CardHeader {
            text: "VPN"
            vi: 0
        }

        CardIconRow {
            vi: 1
            iconInteractive: VpnService.connected
            label: VpnService.connected ? VpnService.name : "Not connected"
            subtitle: VpnService.connected ? ("Proton VPN · " + (VpnService.protocol || "VPN")) : ""
            onIconClicked: VpnService.disconnect()

            iconData: VpnBadge {
                anchors.centerIn: parent
                compact: true
                fgColor: VpnService.connected ? Theme.colHov : Theme.colText2
            }
        }

        CardEmpty {
            visible: !VpnService.connected
            vi: 2
            text: "No saved connections"
        }

        CardList {
            CardListRow {
                visible: VpnService.connected
                vi: 2
                label: VpnService.name
                status: VpnService.busy ? "disconnecting" : "connected"
                active: true
                busy: VpnService.busy
                onClicked: VpnService.disconnect()
            }

            CardListRow {
                vi: 3
                leadingIcon: "external"
                label: "Open Proton VPN"
                onClicked: {
                    root.close();
                    VpnService.openApp();
                }
            }
        }
    }
}
