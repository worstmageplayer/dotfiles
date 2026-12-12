import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import "fuzzy.js" as Fuzzy

PanelWindow {
    id: win

    required property var launcher
    readonly property var lc: launcher

    screen: lc.targetScreen
    visible: true
    color: "transparent"
    surfaceFormat.opaque: false
    implicitWidth: lc.shown ? lc.layerWidth : 1
    anchors {
        top: true
        bottom: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-launcher"
    WlrLayershell.keyboardFocus: lc.isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region {}

    Connections {
        target: win.launcher
        function onOpened() {
            input.text = "";
            input.forceActiveFocus();
        }
    }

    Item {
        id: content
        anchors.fill: parent
        visible: lc.shown

        Item {
            id: pillItem
            x: lc.pillGeo.x - lc.pillGeo.z / 2
            y: lc.pillGeo.y - lc.pillGeo.w / 2
            width: lc.pillGeo.z
            height: lc.pillGeo.w
            opacity: lc.contentOpacity
            clip: true

            Text {
                id: icon
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                text: "󰍉"
                color: Theme.colFg
                opacity: 0.85
                font.family: Theme.fontFamily
                font.pixelSize: 22
            }

            TextInput {
                id: input
                anchors.left: icon.right
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                focus: true
                color: Theme.colFg
                selectionColor: Theme.colHov
                selectedTextColor: Theme.colBg
                cursorVisible: lc.isOpen
                font.family: Theme.fontFamily
                font.pixelSize: 20
                font.weight: Font.Medium
                onTextChanged: lc.setQuery(text)

                cursorDelegate: Rectangle {
                    width: 2
                    color: Theme.colHov
                    visible: input.cursorVisible
                }

                Keys.onPressed: event => {
                    if (!lc.isOpen)
                        return;
                    switch (event.key) {
                    case Qt.Key_Down:
                        lc.move(1);
                        event.accepted = true;
                        break;
                    case Qt.Key_Up:
                        lc.move(-1);
                        event.accepted = true;
                        break;
                    case Qt.Key_Return:
                    case Qt.Key_Enter:
                        lc.launch();
                        event.accepted = true;
                        break;
                    case Qt.Key_Escape:
                        lc.close();
                        event.accepted = true;
                        break;
                    }
                }

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    text: "Search apps"
                    color: Theme.colFg
                    opacity: 0.42
                    visible: !input.text.length
                    font: input.font
                }
            }
        }

        Item {
            id: cardItem
            visible: lc.cardVis
            x: lc.cardGeo.x - lc.cardGeo.z / 2
            y: lc.cardGeo.y - lc.cardGeo.w / 2
            width: lc.cardGeo.z
            height: lc.cardGeo.w
            clip: true

            Column {
                width: parent.width
                y: lc.pad - lc.scroll * lc.rowH

                Repeater {
                    model: lc.results

                    delegate: Item {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property int vi: index - lc.scrollTop
                        readonly property bool near: vi >= -1 && vi <= lc.maxRows
                        readonly property real ap: !near ? 0 : lc.cardOn ? lc.clamp01((lc.clock - lc.rowsAt - 0.26 - Math.max(0, vi) * 0.024) / 0.18) : lc.grow

                        width: cardItem.width
                        height: lc.rowH
                        opacity: near ? ap * lc.clamp01((lc.reveal - 0.6) / 0.4) : 0

                        Text {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.leftMargin: 22
                            anchors.rightMargin: 22
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: (1 - row.ap) * -8
                            visible: row.near
                            text: Fuzzy.highlight(row.modelData.name, row.modelData.pos, Theme.colHov)
                            textFormat: Text.StyledText
                            elide: Text.ElideRight
                            color: row.index === lc.sel ? "#ffffff" : Theme.colFg
                            font.family: Theme.fontFamily
                            font.pixelSize: 16
                        }
                    }
                }
            }
        }

        Repeater {
            model: 8

            delegate: Item {
                id: faller
                required property int index
                readonly property var g: index < lc.fallerGeo.length ? lc.fallerGeo[index] : null
                readonly property var rows: index < lc.fallerRows.length ? lc.fallerRows[index] : []

                visible: g !== null
                x: g ? g.x : 0
                y: g ? g.y : 0
                width: g ? g.w : 0
                height: g ? g.h : 0
                rotation: g ? g.rot * 180 / Math.PI : 0
                opacity: g ? g.fade : 0
                clip: true

                Column {
                    width: parent.width
                    y: faller.g ? faller.g.listY : 0

                    Repeater {
                        model: faller.rows

                        delegate: Item {
                            required property var modelData
                            width: faller.width
                            height: lc.rowH

                            Text {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.leftMargin: 22
                                anchors.rightMargin: 22
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.html
                                textFormat: Text.StyledText
                                elide: Text.ElideRight
                                color: modelData.selected ? "#ffffff" : Theme.colFg
                                font.family: Theme.fontFamily
                                font.pixelSize: 16
                            }
                        }
                    }
                }
            }
        }
    }
}
