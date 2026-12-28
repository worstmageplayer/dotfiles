import QtQuick
import Quickshell
import Quickshell.Networking as Net
import qs
import qs.components
import qs.services

DropdownCard {
    id: root

    property string expandedSsid: ""
    property string pwSsid: ""
    property string pwError: ""
    property var pendingNet: null
    property bool pendingWasKnown: false

    function clearDrawers() {
        expandedSsid = "";
        pwSsid = "";
        pwError = "";
    }

    onCardOpened: {
        clearDrawers();
        pendingNet = null;
        openScanTimer.restart();
    }

    onCardClosed: {
        openScanTimer.stop();
        clearDrawers();
        pendingNet = null;
        WifiService.setScanning(false);
    }

    Timer {
        id: openScanTimer
        interval: 220
        repeat: false
        onTriggered: {
            if (!root.isOpen)
                return;
            WifiService.setScanning(true);
            WifiService.refreshDetail();
        }
    }

    Connections {
        target: WifiService
        function onSsidChanged() {
            if (root.isOpen)
                WifiService.refreshDetail();
        }
        function onConnectedChanged() {
            if (root.isOpen)
                WifiService.refreshDetail();
        }
    }

    Connections {
        target: root.pendingNet
        function onConnectionFailed(reason) {
            if (root.pendingNet && !root.pendingWasKnown)
                root.pendingNet.forget();
            if (reason === Net.ConnectionFailReason.NoSecrets || reason === Net.ConnectionFailReason.WifiAuthTimeout || reason === Net.ConnectionFailReason.WifiClientFailed)
                root.pwError = "Wrong password. Try again";
            else
                root.pwError = "Could not connect. Try again";
        }
        function onConnectedChanged() {
            if (root.pendingNet && root.pendingNet.connected) {
                root.pwSsid = "";
                root.pwError = "";
                root.pendingNet = null;
            }
        }
    }

    CardSection {
        CardIconRow {
            twoLine: true
            icon: "wifi"
            iconInteractive: true
            iconOff: !WifiService.enabled
            iconLevel: WifiService.connected ? WifiService.signal / 100 : 0
            label: WifiService.enabled && WifiService.connected ? WifiService.ssid : "Wi-Fi"
            value: WifiService.enabled && WifiService.connected ? WifiService.signal + "%" : ""
            subtitle: WifiService.enabled && WifiService.connected ? WifiService.detail : ""
            onIconClicked: {
                root.clearDrawers();
                WifiService.toggle();
            }
        }

        InlineDrawer {
            open: WifiService.enabled
            contentHeight: wifiBody.implicitHeight

            Column {
                id: wifiBody
                width: parent.width

                CardEmpty {
                    visible: WifiService.networks.length === 0
                    text: "Scanning..."
                }

                CardList {
                    visible: WifiService.networks.length > 0

            Repeater {
                model: ScriptModel {
                    values: WifiService.networks
                }

                Column {
                    id: netItem
                    required property var modelData
                    required property int index
                    readonly property bool secured: modelData.security !== Net.WifiSecurityType.Open && modelData.security !== Net.WifiSecurityType.Unknown
                    readonly property bool busy: modelData.stateChanging || modelData.state === Net.ConnectionState.Connecting || modelData.state === Net.ConnectionState.Disconnecting
                    readonly property bool showActions: modelData.connected && root.expandedSsid === modelData.name
                    readonly property bool showPw: !modelData.connected && root.pwSsid === modelData.name
                    width: parent.width
                    spacing: 2

                    CardListRow {
                        id: netRow
                        label: netItem.modelData.name
                        active: netItem.modelData.connected
                        busy: netItem.busy
                        onClicked: {
                            if (netItem.modelData.connected) {
                                root.pwSsid = "";
                                root.pwError = "";
                                root.expandedSsid = root.expandedSsid === netItem.modelData.name ? "" : netItem.modelData.name;
                            } else if (netItem.modelData.known || !netItem.secured) {
                                root.clearDrawers();
                                root.pendingWasKnown = netItem.modelData.known;
                                root.pendingNet = netItem.modelData;
                                netItem.modelData.connect();
                            } else {
                                root.expandedSsid = "";
                                root.pwError = "";
                                root.pwSsid = root.pwSsid === netItem.modelData.name ? "" : netItem.modelData.name;
                            }
                        }

                        Icon {
                            visible: netItem.modelData.known
                            anchors.verticalCenter: parent.verticalCenter
                            name: "bookmark"
                            size: Theme.iconListSize
                            strokeWidth: Theme.iconListStroke
                            color: netItem.modelData.connected ? Theme.colSubtle : Theme.colMuted
                        }

                        Icon {
                            visible: netItem.secured
                            anchors.verticalCenter: parent.verticalCenter
                            name: "lock"
                            size: Theme.iconListSize
                            strokeWidth: Theme.iconListStroke
                            color: Theme.colMuted
                        }

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "wifi"
                            size: Theme.iconListSize
                            strokeWidth: Theme.iconListStroke
                            cutColor: netRow.rowBg
                            level: netItem.modelData.signalStrength
                            color: netItem.modelData.connected ? Theme.colSubtle : Theme.colMuted
                        }
                    }

                    InlineDrawer {
                        open: netItem.showActions
                        contentHeight: actRow.implicitHeight

                        CardRow {
                            height: actRow.implicitHeight

                            Row {
                                id: actRow
                                leftPadding: Theme.cardListTextX
                                topPadding: 2
                                bottomPadding: 6
                                spacing: 6

                                ActionButton {
                                    label: "Disconnect"
                                    onClicked: {
                                        netItem.modelData.disconnect();
                                        root.expandedSsid = "";
                                    }
                                }

                                ActionButton {
                                    label: "Forget"
                                    danger: true
                                    onClicked: {
                                        netItem.modelData.forget();
                                        root.expandedSsid = "";
                                    }
                                }
                            }
                        }
                    }

                    InlineDrawer {
                        id: pwDrawer
                        open: netItem.showPw
                        contentHeight: pwCol.implicitHeight

                        function submitPw() {
                            if (pwInput.text.length === 0)
                                return;
                            root.pwError = "";
                            root.pendingWasKnown = false;
                            root.pendingNet = netItem.modelData;
                            netItem.modelData.connectWithPsk(pwInput.text);
                        }

                        Connections {
                            target: netItem
                            function onShowPwChanged() {
                                if (netItem.showPw) {
                                    pwInput.text = "";
                                    Qt.callLater(() => {
                                        if (netItem.showPw)
                                            pwInput.forceActiveFocus();
                                    });
                                } else if (root.pwSsid.length === 0) {
                                    root.focusCard();
                                }
                            }
                        }

                        CardRow {
                            height: pwCol.implicitHeight

                            Column {
                                id: pwCol
                                width: parent.width
                                leftPadding: Theme.cardListTextX
                                rightPadding: 8
                                topPadding: 2
                                bottomPadding: 6
                                spacing: 6

                                Row {
                                    width: parent.width - 40
                                    spacing: 6

                                    Rectangle {
                                        width: Math.max(0, parent.width - connectBtn.width - 6)
                                        height: Theme.buttonHeight
                                        radius: Theme.radiusMd
                                        color: Theme.colCrust
                                        border.width: 1.5
                                        border.color: pwInput.activeFocus ? Theme.colHov : Theme.colSurfaceHi

                                        TextInput {
                                            id: pwInput
                                            anchors.fill: parent
                                            anchors.leftMargin: 10
                                            anchors.rightMargin: 10
                                            verticalAlignment: Text.AlignVCenter
                                            echoMode: TextInput.Password
                                            color: Theme.colFg
                                            selectionColor: Theme.colHov
                                            selectedTextColor: Theme.colBg
                                            clip: true
                                            font {
                                                family: Theme.fontFamily
                                                pixelSize: Theme.textSize
                                                weight: Font.Medium
                                            }
                                            Keys.onReturnPressed: pwDrawer.submitPw()
                                            Keys.onEnterPressed: pwDrawer.submitPw()
                                            Keys.onEscapePressed: {
                                                root.pwSsid = "";
                                                root.pwError = "";
                                            }

                                            UiText {
                                                anchors.fill: parent
                                                verticalAlignment: Text.AlignVCenter
                                                visible: pwInput.text.length === 0
                                                text: "Password"
                                                color: Theme.colMuted
                                                font.weight: Font.Medium
                                            }
                                        }
                                    }

                                    ActionButton {
                                        id: connectBtn
                                        label: "Connect"
                                        primary: true
                                        onClicked: pwDrawer.submitPw()
                                    }
                                }

                                UiText {
                                    visible: root.pwError.length > 0
                                    width: parent.width - 40
                                    text: root.pwError
                                    color: Theme.colRed
                                    wrapMode: Text.WordWrap
                                    font.weight: Font.Medium
                                }
                            }
                        }
                    }
                }
            }
                }
            }
        }
    }
}
