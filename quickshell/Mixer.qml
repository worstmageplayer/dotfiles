import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "./"

DropdownCard {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var sources: Pipewire.nodes.values.filter(n => n.audio && !n.isSink && !n.isStream)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isSink && n.isStream)
    readonly property int appsBase: 2 + outSec.listCount
    readonly property int inputBase: appsBase + (streams.length > 0 ? streams.length + 1 : 0)

    lastVi: inputBase + (source !== null ? 1 + inSec.listCount : 0)

    onCardOpened: {
        outSec.listOpen = false;
        inSec.listOpen = false;
    }

    PwObjectTracker {
        objects: [root.sink, root.source].concat(root.sinks.filter(s => s !== root.sink)).concat(root.sources.filter(s => s !== root.source)).concat(root.streams).filter(o => o)
    }

    function deviceLabel(n) {
        if (!n)
            return "";
        return n.description || n.nickname || n.name || "";
    }

    function nodeLabel(n) {
        if (!n)
            return "";
        const p = n.properties || {};
        return p["application.name"] || n.description || n.nickname || n.name || "";
    }

    DeviceSection {
        id: outSec
        title: "Output"
        kind: "output"
        currentNode: root.sink
        nodes: root.sinks
        baseVi: 0
        onPicked: node => Pipewire.preferredDefaultAudioSink = node
    }

    CardSection {
        card: root
        visible: root.streams.length > 0
        showDivider: true

        CardHeader {
            card: root
            text: "Apps"
            vi: root.appsBase
        }

        Repeater {
            model: ScriptModel {
                values: root.streams
            }

            Channel {
                required property var modelData
                required property int index
                node: modelData
                label: root.nodeLabel(modelData)
                kind: "app"
                letter: (root.nodeLabel(modelData).charAt(0) || "?").toUpperCase()
                tileColor: Theme.colAccents[Math.max(0, index) % Theme.colAccents.length]
                vi: root.appsBase + 1 + index
            }
        }
    }

    DeviceSection {
        id: inSec
        visible: root.source !== null
        showDivider: true
        title: "Input"
        kind: "input"
        currentNode: root.source
        nodes: root.sources
        baseVi: root.inputBase
        onPicked: node => Pipewire.preferredDefaultAudioSource = node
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

        card: root

        CardHeader {
            card: root
            text: sec.title
            vi: sec.baseVi
        }

        Channel {
            node: sec.currentNode
            label: root.deviceLabel(sec.currentNode)
            kind: sec.kind
            pickable: sec.nodes.length > 1
            expanded: sec.listOpen
            onToggled: sec.listOpen = !sec.listOpen
            vi: sec.baseVi + 1
        }

        CardList {
            card: root
            visible: sec.listOpen && sec.nodes.length > 1

            Repeater {
                model: ScriptModel {
                    values: sec.nodes
                }

                CardListRow {
                    required property var modelData
                    required property int index
                    card: root
                    vi: sec.baseVi + 2 + index
                    label: root.deviceLabel(modelData)
                    active: sec.currentNode !== null && modelData !== null && sec.currentNode.id === modelData.id
                    onClicked: {
                        if (sec.currentNode?.id !== modelData.id)
                            sec.picked(modelData);
                        sec.listOpen = false;
                    }
                }
            }
        }
    }

    component Channel: CardIconRow {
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

        function setVolume(v) {
            if (chan.live)
                chan.node.audio.volume = root.clamp01(v);
        }

        card: root
        icon: chan.kind === "app" ? "" : (chan.kind === "input" ? (chan.muted ? "\uf131" : "\uf130") : Volume.iconFor(chan.volPct, chan.muted))
        iconInteractive: true
        iconOff: chan.muted
        value: chan.volPct + "%"
        valueMuted: chan.muted
        onIconClicked: {
            if (chan.live)
                chan.node.audio.muted = !chan.muted;
        }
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
            onMoved: v => chan.setVolume(v)
            onWheeled: steps => chan.setVolume(chan.vol + steps * 0.02)
        }
    }
}
