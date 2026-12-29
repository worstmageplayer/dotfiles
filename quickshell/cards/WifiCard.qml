import QtQuick
import Quickshell
import Quickshell.Networking as Net
import qs
import qs.components
import qs.services

CardPage {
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

    function bucketSignal(s) {
        if (s <= 0)
            return 0;
        return Math.min(3, Math.ceil(s * 3 - 1e-9)) / 3;
    }

    onCardOpened: {
        clearDrawers();
        openScanTimer.restart();
    }

    onCardClosed: {
        openScanTimer.stop();
        clearDrawers();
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
        target: root.pendingNet
        function onConnectionFailed(reason) {
            const failed = root.pendingNet;
            const wasKnown = root.pendingWasKnown;
            root.pendingNet = null;
            if (failed && !wasKnown)
                failed.forget();
            const isAuth = reason === Net.ConnectionFailReason.NoSecrets
                || reason === Net.ConnectionFailReason.WifiAuthTimeout
                || reason === Net.ConnectionFailReason.WifiClientFailed;
            if (root.isOpen) {
                root.pwError = isAuth ? "Wrong password" : "Connection failed";
                if (failed && wasKnown && !failed.connected)
                    root.expandedSsid = failed.name;
            }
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
            subtitle: {
                if (root.pwError.length > 0)
                    return root.pwError;
                return WifiService.enabled && WifiService.connected ? WifiService.detail : "";
            }
            subtitleColor: root.pwError.length > 0 ? Theme.colRed : Theme.colSubtle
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
                    text: WifiService.device ? "Scanning..." : "No Wi-Fi adapter"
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
                            readonly property bool valid: modelData !== null
                            readonly property bool secured: valid && modelData.security !== Net.WifiSecurityType.Open && modelData.security !== Net.WifiSecurityType.Unknown
                            readonly property bool busy: valid && (modelData.stateChanging || modelData.state === Net.ConnectionState.Connecting || modelData.state === Net.ConnectionState.Disconnecting)
                            readonly property bool showActions: valid && (modelData.connected || modelData.known) && root.expandedSsid === modelData.name
                            readonly property bool showPw: valid && !modelData.connected && root.pwSsid === modelData.name
                            width: parent.width
                            spacing: 2

                            onShowPwChanged: {
                                if (!showPw && root.pwSsid.length === 0)
                                    root.focusCard();
                            }

                            Component.onDestruction: {
                                if (valid && root.pwSsid === modelData.name) {
                                    root.pwSsid = "";
                                    root.focusCard();
                                }
                            }

                            CardListRow {
                                id: netRow
                                label: netItem.valid ? netItem.modelData.name : ""
                                active: netItem.valid && netItem.modelData.connected
                                busy: netItem.busy
                                onClicked: {
                                    if (!netItem.valid || netItem.busy)
                                        return;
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

                                Loader {
                                    active: netItem.valid && netItem.modelData.known
                                    visible: active
                                    anchors.verticalCenter: parent.verticalCenter
                                    sourceComponent: Icon {
                                        name: "bookmark"
                                        size: Theme.iconListSize
                                        strokeWidth: Theme.iconListStroke
                                        color: netItem.valid && netItem.modelData.connected ? Theme.colSubtle : Theme.colMuted
                                    }
                                }

                                Loader {
                                    active: netItem.secured
                                    visible: active
                                    anchors.verticalCenter: parent.verticalCenter
                                    sourceComponent: Icon {
                                        name: "lock"
                                        size: Theme.iconListSize
                                        strokeWidth: Theme.iconListStroke
                                        color: Theme.colMuted
                                    }
                                }

                                Icon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: "wifi"
                                    size: Theme.iconListSize
                                    strokeWidth: Theme.iconListStroke
                                    cutColor: netRow.rowBg
                                    level: netItem.valid ? root.bucketSignal(netItem.modelData.signalStrength) : 0
                                    color: netItem.valid && netItem.modelData.connected ? Theme.colSubtle : Theme.colMuted
                                }
                            }

                            InlineDrawer {
                                id: actDrawer
                                open: netItem.showActions
                                contentHeight: actLoader.item ? actLoader.item.height : 0

                                Loader {
                                    id: actLoader
                                    width: parent.width
                                    active: actDrawer.visible
                                    sourceComponent: CardRow {
                                        height: actRow.implicitHeight

                                        Row {
                                            id: actRow
                                            leftPadding: Theme.cardListTextX
                                            topPadding: 2
                                            bottomPadding: 6
                                            spacing: 6

                                            ActionButton {
                                                visible: netItem.valid && netItem.modelData.connected
                                                label: "Disconnect"
                                                onClicked: {
                                                    if (netItem.valid)
                                                        netItem.modelData.disconnect();
                                                    root.expandedSsid = "";
                                                }
                                            }

                                            ActionButton {
                                                visible: netItem.valid && netItem.modelData.known
                                                label: "Forget"
                                                danger: true
                                                onClicked: {
                                                    if (netItem.valid)
                                                        netItem.modelData.forget();
                                                    root.expandedSsid = "";
                                                    root.pwError = "";
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            InlineDrawer {
                                id: pwDrawer
                                open: netItem.showPw
                                contentHeight: pwLoader.item ? pwLoader.item.height : 0

                                Loader {
                                    id: pwLoader
                                    width: parent.width
                                    active: pwDrawer.visible
                                    sourceComponent: CardRow {
                                        id: pwCardRow
                                        height: pwCol.implicitHeight

                                        function submitPw() {
                                            if (!netItem.valid || netItem.busy || pwInput.text.length === 0)
                                                return;
                                            root.pwError = "";
                                            root.pendingWasKnown = false;
                                            root.pendingNet = netItem.modelData;
                                            netItem.modelData.connectWithPsk(pwInput.text);
                                        }

                                        Component.onCompleted: {
                                            Qt.callLater(() => {
                                                if (netItem && pwInput && netItem.showPw)
                                                    pwInput.forceActiveFocus();
                                            });
                                        }

                                        Column {
                                            id: pwCol
                                            width: parent.width
                                            leftPadding: Theme.cardListTextX
                                            rightPadding: 8
                                            topPadding: 2
                                            bottomPadding: 6
                                            spacing: 6

                                            Row {
                                                width: parent.width - Theme.cardListTextX - 8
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
                                                        onTextChanged: {
                                                            if (root.pwError.length > 0 && text.length > 0)
                                                                root.pwError = "";
                                                        }
                                                        Keys.onReturnPressed: pwCardRow.submitPw()
                                                        Keys.onEnterPressed: pwCardRow.submitPw()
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
                                                    onClicked: pwCardRow.submitPw()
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
    }
}
