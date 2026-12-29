import QtQuick
import qs
import qs.components
import qs.services

CardPage {
    id: root

    onCardClosed: VpnService.clearError()

    CardSection {
        CardIconRow {
            id: vpnHero
            twoLine: true
            iconInteractive: VpnService.connected && !VpnService.busy
            label: VpnService.connected ? VpnService.name : "VPN"
            subtitle: {
                if (VpnService.error.length > 0)
                    return VpnService.error;
                if (VpnService.connected)
                    return VpnService.protocol || "WireGuard";
                return "";
            }
            subtitleColor: VpnService.error.length > 0 ? Theme.colRed : Theme.colSubtle
            onIconClicked: VpnService.disconnect()

            iconData: VpnBadge {
                anchors.centerIn: parent
                size: Theme.iconRowSize
                strokeWidth: Theme.iconRowStroke
                centerWhenDisconnected: true
                fgColor: (!VpnService.connected && !VpnService.busy) ? Theme.colRed : vpnHero.tileInk
                cutColor: vpnHero.tileBackdrop
                connected: VpnService.connected
                connecting: VpnService.busy
                country: VpnService.activeCountry
            }
        }

        CardList {
            Repeater {
                model: VpnService.countries

                CardListRow {
                    required property var modelData
                    readonly property bool isCurrent: VpnService.connected && VpnService.activeCountry === modelData.code
                    readonly property bool isConnecting: VpnService.busy && VpnService.action === "connecting" && VpnService.targetCountry === modelData.code
                    readonly property bool isDisconnecting: isCurrent && VpnService.busy && VpnService.action === "disconnecting"

                    label: modelData.name
                    active: isCurrent
                    busy: isConnecting || isDisconnecting
                    status: modelData.code
                    onClicked: {
                        if (VpnService.busy)
                            return;
                        if (isCurrent)
                            VpnService.disconnect();
                        else
                            VpnService.connectCountry(modelData.code);
                    }
                }
            }
        }
    }
}
