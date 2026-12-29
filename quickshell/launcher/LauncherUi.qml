import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs
import qs.components
import "fuzzy.js" as Fuzzy

PanelWindow {
    id: win

    required property var launcher
    readonly property var lc: launcher
    property real lastMouseX: -1
    property real lastMouseY: -1
    property real wheelAccum: 0

    screen: lc.targetScreen
    visible: lc.shown
    color: "transparent"
    surfaceFormat.opaque: false
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-launcher"
    WlrLayershell.keyboardFocus: lc.isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region {
        item: backdropHit
    }

    Item {
        id: backdropHit
        x: 0
        y: 0
        width: lc.isOpen ? win.width : 0
        height: lc.isOpen ? win.height : 0
    }

    Connections {
        target: win.launcher
        function onOpened() {
            win.lastMouseX = -1;
            win.lastMouseY = -1;
            win.wheelAccum = 0;
            input.text = "";
            input.forceActiveFocus();
            Qt.callLater(() => {
                if (lc.isOpen)
                    input.forceActiveFocus();
            });
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: lc.isOpen
        acceptedButtons: Qt.AllButtons
        onPressed: lc.close()
    }

    Item {
        id: content
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: lc.layerWidth
        visible: lc.shown

        Item {
            id: pillItem
            x: lc.pillGeo.x - lc.pillGeo.z / 2
            y: lc.pillGeo.y - lc.pillGeo.w / 2
            width: lc.pillGeo.z
            height: lc.pillGeo.w
            opacity: lc.contentOpacity
            clip: true

            MouseArea {
                anchors.fill: parent
                onPressed: {
                    input.forceActiveFocus();
                }
            }

            Item {
                id: searchIcon
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                width: 20
                height: 20
                opacity: 0.85

                Shape {
                    width: 24
                    height: 24
                    scale: 20 / 24
                    transformOrigin: Item.TopLeft
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        strokeColor: Theme.colFg
                        fillColor: "transparent"
                        strokeWidth: 2.3
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin

                        PathSvg {
                            path: "M17 10.5A6.5 6.5 0 1 1 4 10.5A6.5 6.5 0 1 1 17 10.5Z"
                        }
                    }

                    ShapePath {
                        strokeColor: Theme.colFg
                        fillColor: "transparent"
                        strokeWidth: 2.3
                        capStyle: ShapePath.RoundCap

                        PathSvg {
                            path: "M15.1 15.1L20 20"
                        }
                    }
                }
            }

            TextInput {
                id: input
                anchors.left: searchIcon.right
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
                    if (event.modifiers & Qt.ControlModifier) {
                        if (event.key === Qt.Key_J) {
                            lc.move(1);
                            event.accepted = true;
                            return;
                        }
                        if (event.key === Qt.Key_K) {
                            lc.move(-1);
                            event.accepted = true;
                            return;
                        }
                    }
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

                UiText {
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

            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => {
                    if (!lc.isOpen || !lc.results.length)
                        return;
                    const dy = event.angleDelta.y;
                    if (dy === 0)
                        return;
                    if ((dy > 0 && win.wheelAccum < 0) || (dy < 0 && win.wheelAccum > 0))
                        win.wheelAccum = 0;
                    win.wheelAccum += dy;
                    const steps = Math.trunc(win.wheelAccum / 120);
                    if (steps !== 0) {
                        win.wheelAccum -= steps * 120;
                        lc.move(-steps);
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: lc.isOpen
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                function indexAtY(my) {
                    return Math.floor((my - (lc.pad - lc.scroll * lc.rowH)) / lc.rowH);
                }
                onPressed: {}
                onPositionChanged: mouse => {
                    if (!lc.isOpen)
                        return;
                    const pt = mapToItem(content, mouse.x, mouse.y);
                    if (win.lastMouseX < 0) {
                        win.lastMouseX = pt.x;
                        win.lastMouseY = pt.y;
                        return;
                    }
                    if (Math.abs(pt.x - win.lastMouseX) > 1 || Math.abs(pt.y - win.lastMouseY) > 1) {
                        win.lastMouseX = pt.x;
                        win.lastMouseY = pt.y;
                        const idx = indexAtY(mouse.y);
                        if (idx >= 0 && idx < lc.results.length && lc.sel !== idx)
                            lc.setSel(idx);
                    }
                }
                onClicked: mouse => {
                    if (!lc.isOpen)
                        return;
                    const idx = indexAtY(mouse.y);
                    if (idx >= 0 && idx < lc.results.length) {
                        lc.setSel(idx);
                        lc.launch();
                    }
                }
            }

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

                        UiText {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.leftMargin: 22
                            anchors.rightMargin: 22
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: (1 - row.ap) * -8
                            visible: row.near && row.modelData !== null
                            text: row.modelData ? Fuzzy.highlight(row.modelData.name, row.modelData.pos, Theme.colHov) : ""
                            textFormat: Text.StyledText
                            elide: Text.ElideRight
                            color: row.index === lc.sel ? Theme.colSelText : Theme.colFg
                            font.pixelSize: Theme.fontSize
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
                            id: fRow
                            required property var modelData
                            width: faller.width
                            height: lc.rowH

                            UiText {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.leftMargin: 22
                                anchors.rightMargin: 22
                                anchors.verticalCenter: parent.verticalCenter
                                text: fRow.modelData ? fRow.modelData.html : ""
                                textFormat: Text.StyledText
                                elide: Text.ElideRight
                                color: fRow.modelData && fRow.modelData.selected ? Theme.colSelText : Theme.colFg
                                font.pixelSize: Theme.fontSize
                            }
                        }
                    }
                }
            }
        }
    }
}
