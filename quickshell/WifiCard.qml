import QtQuick
import Quickshell
import Quickshell.Networking as Net
import "./"

DropdownCard {
    id: root

    property string expandedSsid: ""
    property string pwSsid: ""
    property string pwError: ""
    property var pendingNet: null
    property bool pendingWasKnown: false

    lastVi: Network.wifiEnabled ? 1 + Math.max(1, Network.sortedNetworks.length) : 1
    syncHeightWhenOpen: true

    onCardOpened: {
        expandedSsid = "";
        pwSsid = "";
        pwError = "";
        pendingNet = null;
        openScanTimer.restart();
    }

    onCardClosed: {
        openScanTimer.stop();
        expandedSsid = "";
        pwSsid = "";
        pwError = "";
        pendingNet = null;
        if (Network.wifiDevice)
            Network.wifiDevice.scannerEnabled = false;
    }

    Timer {
        id: openScanTimer
        interval: 220
        repeat: false
        onTriggered: {
            if (!root.isOpen)
                return;
            if (Network.wifiDevice)
                Network.wifiDevice.scannerEnabled = true;
            Network.refreshWifiDetail();
        }
    }

    Connections {
        target: Network
        function onWifiSsidChanged() {
            if (root.isOpen)
                Network.refreshWifiDetail();
        }
        function onWifiConnectedChanged() {
            if (root.isOpen)
                Network.refreshWifiDetail();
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
        card: root

        CardHeader {
            card: root
            text: "Wi-Fi"
            vi: 0
        }

        CardIconRow {
            card: root
            vi: 1
            icon: Network.wifiIcon
            iconInteractive: true
            iconOff: !Network.wifiEnabled
            label: !Network.wifiEnabled ? "Wi-Fi off" : (Network.wifiConnected ? Network.wifiSsid : "Not connected")
            value: !Network.wifiEnabled ? "off" : (Network.wifiConnected ? Network.wifiSignal + "%" : "")
            valueMuted: !Network.wifiEnabled
            subtitle: !Network.wifiEnabled ? "Click the icon to turn it on" : (Network.wifiConnected ? Network.wifiDetail : "Choose a network below")
            onIconClicked: {
                root.expandedSsid = "";
                root.pwSsid = "";
                root.pwError = "";
                Network.toggleWifi();
            }
        }

        Text {
            visible: Network.wifiEnabled && Network.sortedNetworks.length === 0
            x: 42
            width: root.cardW - 32 - 42
            height: 30
            topPadding: 2
            bottomPadding: 4
            verticalAlignment: Text.AlignVCenter
            text: "Scanning for networks..."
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
            visible: Network.wifiEnabled && Network.sortedNetworks.length > 0
            width: root.cardW - 32
            leftPadding: 38
            topPadding: 2
            bottomPadding: 4
            spacing: 2

            Repeater {
                model: ScriptModel {
                    values: Network.sortedNetworks
                }

                Column {
                    id: netItem
                    required property var modelData
                    required property int index
                    readonly property bool secured: modelData.security !== Net.WifiSecurityType.Open && modelData.security !== Net.WifiSecurityType.Unknown
                    readonly property bool busy: modelData.stateChanging || modelData.state === Net.ConnectionState.Connecting || modelData.state === Net.ConnectionState.Disconnecting
                    readonly property bool showActions: modelData.connected && root.expandedSsid === modelData.name
                    readonly property bool showPw: !modelData.connected && root.pwSsid === modelData.name
                    width: root.cardW - 32 - 38
                    spacing: 2

                    CardListRow {
                        card: root
                        vi: 2 + netItem.index
                        label: netItem.modelData.name
                        active: netItem.modelData.connected
                        busy: netItem.busy
                        onClicked: {
                            if (netItem.modelData.connected) {
                                root.pwSsid = "";
                                root.pwError = "";
                                root.expandedSsid = root.expandedSsid === netItem.modelData.name ? "" : netItem.modelData.name;
                            } else if (netItem.modelData.known || !netItem.secured) {
                                root.expandedSsid = "";
                                root.pwSsid = "";
                                root.pwError = "";
                                root.pendingWasKnown = netItem.modelData.known;
                                root.pendingNet = netItem.modelData;
                                netItem.modelData.connect();
                            } else {
                                root.expandedSsid = "";
                                root.pwError = "";
                                root.pwSsid = root.pwSsid === netItem.modelData.name ? "" : netItem.modelData.name;
                            }
                        }

                        Text {
                            visible: netItem.modelData.connected || netItem.modelData.state === Net.ConnectionState.Connecting || netItem.modelData.known
                            anchors.verticalCenter: parent.verticalCenter
                            text: {
                                if (netItem.modelData.connected)
                                    return "connected";
                                if (netItem.modelData.state === Net.ConnectionState.Connecting)
                                    return "connecting";
                                return "saved";
                            }
                            color: netItem.modelData.connected ? Theme.colSubtle : Theme.colMuted
                            font {
                                family: Theme.fontFamily
                                pixelSize: 12
                                weight: Font.Medium
                            }
                        }

                        Text {
                            visible: netItem.secured
                            anchors.verticalCenter: parent.verticalCenter
                            text: "\udb80\udf3e"
                            color: Theme.colMuted
                            font {
                                family: Theme.fontFamily
                                pixelSize: 13
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Network.iconForSignal(Math.round(netItem.modelData.signalStrength * 100))
                            color: Theme.colMuted
                            font {
                                family: Theme.fontFamily
                                pixelSize: 13
                            }
                        }
                    }

                    Item {
                        width: parent.width
                        height: netItem.showActions ? actRow.implicitHeight : 0
                        clip: true
                        visible: height > 0.5
                        opacity: netItem.showActions ? 1 : 0

                        Behavior on height {
                            NumberAnimation {
                                duration: 220
                                easing.type: Easing.OutCubic
                            }
                        }

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 160
                                easing.type: Easing.OutCubic
                            }
                        }

                        Row {
                            id: actRow
                            leftPadding: 32
                            topPadding: 2
                            bottomPadding: 6
                            spacing: 6

                            ActionBtn {
                                label: "Disconnect"
                                onClicked: {
                                    netItem.modelData.disconnect();
                                    root.expandedSsid = "";
                                }
                            }

                            ActionBtn {
                                label: "Forget"
                                danger: true
                                onClicked: {
                                    netItem.modelData.forget();
                                    root.expandedSsid = "";
                                }
                            }
                        }
                    }

                    Item {
                        id: pwDrawer
                        width: parent.width
                        height: netItem.showPw ? pwCol.implicitHeight : 0
                        clip: true
                        visible: height > 0.5
                        opacity: netItem.showPw ? 1 : 0

                        Behavior on height {
                            NumberAnimation {
                                duration: 220
                                easing.type: Easing.OutCubic
                            }
                        }

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 160
                                easing.type: Easing.OutCubic
                            }
                        }

                        Connections {
                            target: netItem
                            function onShowPwChanged() {
                                if (netItem.showPw) {
                                    pwInput.text = "";
                                    pwInput.forceActiveFocus();
                                }
                            }
                        }

                        Column {
                            id: pwCol
                            width: parent.width
                            leftPadding: 32
                            rightPadding: 8
                            topPadding: 2
                            bottomPadding: 6
                            spacing: 6

                            Row {
                                width: parent.width - 40
                                spacing: 6

                                Rectangle {
                                    width: Math.max(0, parent.width - connectBtn.width - 6)
                                    height: 28
                                    radius: 8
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
                                            pixelSize: 12
                                            weight: Font.Medium
                                        }
                                        Keys.onReturnPressed: connectBtn.submit()
                                        Keys.onEnterPressed: connectBtn.submit()
                                        Keys.onEscapePressed: {
                                            root.pwSsid = "";
                                            root.pwError = "";
                                        }

                                        Text {
                                            anchors.fill: parent
                                            verticalAlignment: Text.AlignVCenter
                                            visible: pwInput.text.length === 0
                                            text: "Password"
                                            color: Theme.colMuted
                                            font: pwInput.font
                                        }
                                    }
                                }

                                Rectangle {
                                    id: connectBtn
                                    width: connectTxt.implicitWidth + 20
                                    height: 28
                                    radius: 8
                                    color: connectArea.containsMouse ? Theme.fillHover : Theme.colHov

                                    function submit() {
                                        if (pwInput.text.length === 0)
                                            return;
                                        root.pwError = "";
                                        root.pendingWasKnown = false;
                                        root.pendingNet = netItem.modelData;
                                        netItem.modelData.connectWithPsk(pwInput.text);
                                    }

                                    Text {
                                        id: connectTxt
                                        anchors.centerIn: parent
                                        text: "Connect"
                                        color: Theme.colBg
                                        font {
                                            family: Theme.fontFamily
                                            pixelSize: 12
                                            bold: true
                                        }
                                    }

                                    MouseArea {
                                        id: connectArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: connectBtn.submit()
                                    }
                                }
                            }

                            Text {
                                visible: root.pwError.length > 0
                                width: parent.width - 40
                                text: root.pwError
                                color: Theme.colRed
                                wrapMode: Text.WordWrap
                                font {
                                    family: Theme.fontFamily
                                    pixelSize: 12
                                    weight: Font.Medium
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    component ActionBtn: Rectangle {
        id: ab
        property string label: ""
        property bool danger: false
        signal clicked()

        width: abTxt.implicitWidth + 20
        height: 28
        radius: 8
        color: abArea.containsMouse ? Theme.colSurfaceHi : Theme.colSurface

        Text {
            id: abTxt
            anchors.centerIn: parent
            text: ab.label
            color: ab.danger ? Theme.colRed : Theme.colFg
            font {
                family: Theme.fontFamily
                pixelSize: 12
                bold: true
            }
        }

        MouseArea {
            id: abArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: ab.clicked()
        }
    }
}
