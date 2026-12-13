import QtQuick
import "./"

DropdownCard {
    id: root

    lastVi: 3

    CardSection {
        card: root

        CardHeader {
            card: root
            text: "VPN"
            vi: 0
        }

        CardIconRow {
            card: root
            vi: 1
            iconInteractive: Network.vpnConnected
            label: Network.vpnConnected ? Network.vpnName : "Not connected"
            subtitle: Network.vpnConnected ? ("Proton VPN · " + (Network.vpnProtocol || "VPN")) : ""
            onIconClicked: Network.disconnectVpn()

            iconData: Rectangle {
                anchors.centerIn: parent
                color: "transparent"
                border.color: Network.vpnConnected ? Theme.colHov : Theme.colText2
                border.width: 1.5
                radius: 4
                width: badgeTxt.implicitWidth + 6
                height: badgeTxt.implicitHeight + 4

                UiText {
                    id: badgeTxt
                    anchors.centerIn: parent
                    text: "VPN"
                    color: Network.vpnConnected ? Theme.colHov : Theme.colText2
                    font.pixelSize: 9
                    font.weight: Font.ExtraBold
                }
            }
        }

        CardEmpty {
            visible: !Network.vpnConnected
            card: root
            vi: 2
            text: "No saved connections"
        }

        CardList {
            card: root

            CardListRow {
                visible: Network.vpnConnected
                card: root
                vi: 2
                label: Network.vpnName
                status: Network.vpnBusy ? "disconnecting" : "connected"
                active: true
                busy: Network.vpnBusy
                onClicked: Network.disconnectVpn()
            }

            CardListRow {
                card: root
                vi: 3
                leadingGlyph: "\udb80\udfcc"
                label: "Open Proton VPN"
                onClicked: {
                    root.close();
                    Network.openProtonVpn();
                }
            }
        }
    }
}
