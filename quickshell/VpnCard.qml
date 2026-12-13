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
            iconActive: Network.vpnConnected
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

                Text {
                    id: badgeTxt
                    anchors.centerIn: parent
                    text: "VPN"
                    color: Network.vpnConnected ? Theme.colHov : Theme.colText2
                    font {
                        family: Theme.fontFamily
                        pixelSize: 9
                        weight: Font.ExtraBold
                    }
                }
            }
        }

        Text {
            visible: !Network.vpnConnected
            x: 42
            width: root.cardW - 32 - 42
            height: 30
            topPadding: 2
            bottomPadding: 4
            verticalAlignment: Text.AlignVCenter
            text: "No saved connections"
            color: Theme.colMuted
            opacity: root.lineOpacity(2)
            transform: Translate {
                y: root.lineShift(2)
            }
            font {
                family: Theme.fontFamily
                pixelSize: 12
                weight: Font.Medium
            }
        }

        Column {
            width: root.cardW - 32
            leftPadding: 38
            topPadding: 2
            bottomPadding: 4
            spacing: 2

            CardListRow {
                visible: Network.vpnConnected
                card: root
                vi: 2
                label: Network.vpnName
                active: true
                busy: Network.vpnBusy
                onClicked: Network.disconnectVpn()

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Network.vpnBusy ? "disconnecting" : "connected"
                    color: Theme.colSubtle
                    font {
                        family: Theme.fontFamily
                        pixelSize: 12
                        weight: Font.Medium
                    }
                }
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
