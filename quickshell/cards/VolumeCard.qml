import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs
import qs.components
import qs.services

DropdownCard {
    id: root

    readonly property int appsBase: 2 + outSec.listCount
    readonly property int inputBase: appsBase + (AudioService.streams.length > 0 ? AudioService.streams.length + 1 : 0)

    trackContentHeight: true

    onCardOpened: {
        outSec.listOpen = false;
        inSec.listOpen = false;
    }

    DeviceSection {
        id: outSec
        title: "Output"
        kind: "output"
        currentNode: AudioService.defaultSink
        nodes: AudioService.sinks
        baseVi: 0
        onPicked: node => AudioService.setDefaultSink(node)
    }

    CardSection {
        visible: AudioService.streams.length > 0
        showDivider: true

        CardHeader {
            text: "Apps"
            vi: root.appsBase
        }

        Repeater {
            model: ScriptModel {
                values: AudioService.streams
            }

            ChannelRow {
                required property var modelData
                required property int index
                node: modelData
                label: AudioService.streamLabel(modelData)
                kind: "app"
                letter: (AudioService.streamLabel(modelData).charAt(0) || "?").toUpperCase()
                tileColor: Theme.colAccents[Math.max(0, index) % Theme.colAccents.length]
                vi: root.appsBase + 1 + index
            }
        }
    }

    DeviceSection {
        id: inSec
        visible: AudioService.defaultSource !== null
        showDivider: true
        title: "Input"
        kind: "input"
        currentNode: AudioService.defaultSource
        nodes: AudioService.sources
        baseVi: root.inputBase
        onPicked: node => AudioService.setDefaultSource(node)
    }

    component DeviceSection: CardSection {
        id: sec
        property string title: ""
        property string kind: "output"
        property PwNode currentNode: null
        property var nodes: []
        property int baseVi: 0
        property bool listOpen: false
        readonly property int listCount: listOpen && nodes.length > 1 ? nodes.length : 0
        signal picked(PwNode node)

        CardHeader {
            text: sec.title
            vi: sec.baseVi
        }

        ChannelRow {
            node: sec.currentNode
            label: AudioService.deviceLabel(sec.currentNode)
            kind: sec.kind
            pickable: sec.nodes.length > 1
            expanded: sec.listOpen
            onToggled: sec.listOpen = !sec.listOpen
            vi: sec.baseVi + 1
        }

        InlineDrawer {
            open: sec.listOpen && sec.nodes.length > 1
            contentHeight: devList.implicitHeight

            CardList {
                id: devList

                Repeater {
                    model: ScriptModel {
                        values: sec.nodes
                    }

                    CardListRow {
                        required property var modelData
                        required property int index
                        vi: sec.baseVi + 2 + index
                        label: AudioService.deviceLabel(modelData)
                        active: sec.currentNode !== null && modelData !== null && sec.currentNode.id === modelData.id
                        onClicked: {
                            sec.picked(modelData);
                            sec.listOpen = false;
                        }
                    }
                }
            }
        }
    }

    component ChannelRow: CardIconRow {
        id: chan
        property PwNode node: null
        property string kind: "output"
        property string letter: ""
        property color tileColor: "transparent"
        signal toggled()

        readonly property bool live: node !== null && node.audio !== null
        readonly property real vol: live && !isNaN(node.audio.volume) ? node.audio.volume : 0
        readonly property int volPct: Math.round(vol * 100)
        readonly property bool muted: live ? Boolean(node.audio.muted) : false

        icon: chan.kind === "app" ? "" : (chan.kind === "input" ? "mic" : "volume")
        iconInteractive: true
        iconOff: chan.muted
        iconLevel: chan.vol
        value: chan.volPct + "%"
        valueMuted: chan.muted
        onIconClicked: AudioService.toggleMute(chan.node)
        onLabelClicked: chan.toggled()

        iconData: Rectangle {
            visible: chan.kind === "app"
            anchors.centerIn: parent
            width: 24
            height: 24
            radius: 7
            color: chan.muted ? Theme.colSurfaceHi : chan.tileColor

            UiText {
                anchors.centerIn: parent
                text: chan.letter
                color: chan.muted ? Theme.colSubtle : Theme.colBg
                font.weight: Font.ExtraBold
            }

            Rectangle {
                visible: chan.muted
                anchors.centerIn: parent
                width: 18
                height: 2
                radius: 1
                color: Theme.colRed
                rotation: -45
                antialiasing: true
            }
        }

        CardBar {
            value: chan.vol
            muted: chan.muted
            interactive: true
            onMoved: v => AudioService.setVolume(chan.node, v)
            onWheeled: steps => AudioService.setVolume(chan.node, chan.vol + steps * 0.02)
        }
    }
}
