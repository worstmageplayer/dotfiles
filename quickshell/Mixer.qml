import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "./"

DropdownCard {
    id: root

    property bool outputListOpen: false
    property bool inputListOpen: false

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var sources: Pipewire.nodes.values.filter(n => n.audio && !n.isSink && !n.isStream)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isSink && n.isStream)
    readonly property int outListCount: outputListOpen && sinks.length > 1 ? sinks.length : 0
    readonly property int appsBase: 2 + outListCount
    readonly property int inputBase: appsBase + (streams.length > 0 ? streams.length + 1 : 0)
    readonly property int inListCount: inputListOpen && sources.length > 1 ? sources.length : 0

    lastVi: inputBase + (source !== null ? 1 + inListCount : 0)

    onCardOpened: {
        outputListOpen = false;
        inputListOpen = false;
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

    CardSection {
        card: root

        CardHeader {
            card: root
            text: "Output"
            vi: 0
        }

        Channel {
            node: root.sink
            label: root.deviceLabel(root.sink)
            kind: "output"
            pickable: root.sinks.length > 1
            expanded: root.outputListOpen
            onToggled: root.outputListOpen = !root.outputListOpen
            vi: 1
        }

        Column {
            visible: root.outputListOpen && root.sinks.length > 1
            width: root.cardW - 32
            leftPadding: 38
            topPadding: 2
            bottomPadding: 4
            spacing: 2

            Repeater {
                model: ScriptModel {
                    values: root.sinks
                }

                CardListRow {
                    required property var modelData
                    required property int index
                    card: root
                    vi: 2 + index
                    label: root.deviceLabel(modelData)
                    active: root.sink !== null && modelData !== null && root.sink.id === modelData.id
                    onClicked: {
                        if (root.sink?.id !== modelData.id)
                            Pipewire.preferredDefaultAudioSink = modelData;
                        root.outputListOpen = false;
                    }
                }
            }
        }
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

    CardSection {
        card: root
        visible: root.source !== null
        showDivider: true

        CardHeader {
            card: root
            text: "Input"
            vi: root.inputBase
        }

        Channel {
            node: root.source
            label: root.deviceLabel(root.source)
            kind: "input"
            pickable: root.sources.length > 1
            expanded: root.inputListOpen
            onToggled: root.inputListOpen = !root.inputListOpen
            vi: root.inputBase + 1
        }

        Column {
            visible: root.inputListOpen && root.sources.length > 1
            width: root.cardW - 32
            leftPadding: 38
            topPadding: 2
            bottomPadding: 4
            spacing: 2

            Repeater {
                model: ScriptModel {
                    values: root.sources
                }

                CardListRow {
                    required property var modelData
                    required property int index
                    card: root
                    vi: root.inputBase + 2 + index
                    label: root.deviceLabel(modelData)
                    active: root.source !== null && modelData !== null && root.source.id === modelData.id
                    onClicked: {
                        if (root.source?.id !== modelData.id)
                            Pipewire.preferredDefaultAudioSource = modelData;
                        root.inputListOpen = false;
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

            Text {
                anchors.centerIn: parent
                text: chan.letter
                color: chan.muted ? Theme.colSubtle : Theme.colBg
                font {
                    family: Theme.fontFamily
                    pixelSize: 12
                    weight: Font.ExtraBold
                }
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
