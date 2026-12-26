import QtQuick
import qs
import qs.components
import qs.services

DropdownCard {
    id: root

    onCardClosed: VpnService.clearError()

    CardSection {
        CardHeader {
            text: "VPN"
        }

        CardIconRow {
            iconInteractive: VpnService.connected && !VpnService.busy
            label: VpnService.connected ? VpnService.name : "Not connected"
            subtitle: {
                if (VpnService.busy && VpnService.action === "connecting")
                    return "Connecting to " + VpnService.targetCountry + "...";
                if (VpnService.busy && VpnService.action === "disconnecting")
                    return "Disconnecting...";
                if (VpnService.connected)
                    return "Proton VPN · " + (VpnService.protocol || "VPN");
                return "";
            }
            onIconClicked: VpnService.disconnect()

            iconData: VpnBadge {
                anchors.centerIn: parent
                compact: true
                fgColor: VpnService.connected ? Theme.colHov : Theme.colText2
            }
        }

        CardRow {
            visible: VpnService.error.length > 0
            height: errText.implicitHeight + 4

            UiText {
                id: errText
                x: Theme.cardListIndent + 8
                width: Math.max(0, parent.width - x - 8)
                anchors.verticalCenter: parent.verticalCenter
                text: VpnService.error
                color: Theme.colRed
                wrapMode: Text.WordWrap
            }
        }

        CardList {
            CardListRow {
                visible: VpnService.connected && !VpnService.isPinnedCountry
                label: VpnService.name
                status: VpnService.busy && VpnService.action === "disconnecting" ? "disconnecting" : "connected"
                active: true
                busy: VpnService.busy && VpnService.action === "disconnecting"
                onClicked: VpnService.disconnect()
            }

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
                    status: isConnecting ? "connecting" : (isDisconnecting ? "disconnecting" : (isCurrent ? "connected" : modelData.code))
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
