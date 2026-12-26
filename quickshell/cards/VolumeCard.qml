import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs
import qs.components
import qs.services

DropdownCard {
    id: root

    onCardOpened: {
        outSec.listOpen = false;
        inSec.listOpen = false;
        eqSec.presetsOpen = false;
        eqSec.saveOpen = false;
    }

    onCardClosed: {
        eqSec.presetsOpen = false;
        eqSec.saveOpen = false;
    }

    DeviceSection {
        id: outSec
        title: "Output"
        kind: "output"
        currentNode: AudioService.activeOutputSink
        volumeNode: AudioService.defaultSink
        nodes: AudioService.sinks
        onPicked: node => AudioService.setDefaultSink(node)
    }

    CardSection {
        visible: AudioService.streams.length > 0
        showDivider: true

        CardHeader {
            text: "Apps"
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
        onPicked: node => AudioService.setDefaultSource(node)
    }

    CardSection {
        id: eqSec
        showDivider: true

        property bool eqOpen: false
        property bool presetsOpen: false
        property bool saveOpen: false
        property int activeBand: -1

        function formatDb(v) {
            const rounded = Math.round(v * 2) / 2;
            const sign = rounded > 0 ? "+" : "";
            return sign + (rounded % 1 === 0 ? rounded.toFixed(0) : rounded.toFixed(1)) + " dB";
        }

        function submitSave() {
            if (EqService.saveCustomPreset(presetInput.text)) {
                presetInput.text = "";
                eqSec.saveOpen = false;
                root.focusCard();
            }
        }

        CardHeader {
            text: "Equalizer"
        }

        CardIconRow {
            icon: "equalizer"
            iconInteractive: true
            iconOff: !EqService.enabled
            label: EqService.activePreset
            value: {
                if (!EqService.available)
                    return "inactive";
                if (!EqService.enabled)
                    return "off";
                return EqService.preampDb < -0.05 ? eqSec.formatDb(EqService.preampDb) : "on";
            }
            valueMuted: !EqService.enabled || !EqService.available
            subtitle: EqService.activeDeviceLabel
            pickable: true
            expanded: eqSec.eqOpen
            onIconClicked: EqService.toggleEnabled()
            onLabelClicked: {
                eqSec.eqOpen = !eqSec.eqOpen;
                if (!eqSec.eqOpen) {
                    eqSec.presetsOpen = false;
                    eqSec.saveOpen = false;
                }
            }
        }

        InlineDrawer {
            open: eqSec.eqOpen
            contentHeight: eqBody.implicitHeight

            Column {
                id: eqBody
                width: parent.width
                topPadding: 4
                spacing: 8

                CardRow {
                    visible: !EqService.available
                    height: inactiveHint.implicitHeight

                    UiText {
                        id: inactiveHint
                        width: parent.width
                        text: "Link pipewire/10-eq.conf and restart PipeWire to activate"
                        color: Theme.colMuted
                        wrapMode: Text.WordWrap
                        font.pixelSize: 11
                    }
                }

                CardRow {
                    height: 146

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusLg
                        color: Theme.colCrust

                        Column {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 6

                            Item {
                                width: parent.width
                                height: 14

                                UiText {
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: eqSec.activeBand >= 0 ? EqService.bandLabels[eqSec.activeBand] + " Hz" : "10-Band EQ"
                                    color: eqSec.activeBand >= 0 ? Theme.colFg : Theme.colMuted
                                    font.pixelSize: 10
                                    font.bold: eqSec.activeBand >= 0
                                }

                                UiText {
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: {
                                        if (eqSec.activeBand >= 0)
                                            return eqSec.formatDb(EqService.gains[eqSec.activeBand]);
                                        if (!EqService.enabled)
                                            return "Bypassed";
                                        return EqService.preampDb < -0.05 ? "Preamp " + eqSec.formatDb(EqService.preampDb) : "±12 dB";
                                    }
                                    color: eqSec.activeBand >= 0 ? Theme.colHov : Theme.colMuted
                                    font.pixelSize: 10
                                    font.weight: Font.Medium
                                    tnum: true
                                }
                            }

                            Row {
                                width: parent.width
                                height: parent.height - 20

                                Repeater {
                                    model: 10

                                    Item {
                                        id: bandItem
                                        required property int index
                                        readonly property real gain: EqService.gains[index] || 0
                                        readonly property real norm: (gain - EqService.minGain) / (EqService.maxGain - EqService.minGain)
                                        readonly property bool hovered: bandArea.containsMouse || bandArea.pressed

                                        width: parent.width / 10
                                        height: parent.height

                                        Item {
                                            id: trackBox
                                            anchors.top: parent.top
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.bottom: freqText.top
                                            anchors.bottomMargin: 5

                                            readonly property real pad: 5
                                            readonly property real usableH: Math.max(1, height - pad * 2)
                                            readonly property real midY: pad + usableH / 2
                                            readonly property real thumbY: pad + (1 - bandItem.norm) * usableH

                                            Rectangle {
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                y: trackBox.pad
                                                width: 4
                                                height: trackBox.usableH
                                                radius: 2
                                                color: Theme.colSurface
                                            }

                                            Rectangle {
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                y: trackBox.midY - 0.5
                                                width: 10
                                                height: 1
                                                color: Theme.colSurfaceHi
                                            }

                                            Rectangle {
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                y: Math.min(trackBox.midY, trackBox.thumbY)
                                                width: 4
                                                height: Math.abs(trackBox.thumbY - trackBox.midY)
                                                radius: 2
                                                color: !EqService.enabled ? Theme.colMuted : (bandItem.hovered ? Theme.fillHover : Theme.colHov)
                                                Behavior on color {
                                                    ColorAnimation {
                                                        duration: 120
                                                    }
                                                }
                                            }

                                            Rectangle {
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                y: trackBox.thumbY - height / 2
                                                width: bandItem.hovered ? 10 : 8
                                                height: width
                                                radius: width / 2
                                                color: !EqService.enabled ? Theme.colSubtle : (bandItem.hovered ? Theme.colFg : Theme.colHov)
                                                Behavior on width {
                                                    NumberAnimation {
                                                        duration: 100
                                                    }
                                                }
                                            }

                                            WheelArea {
                                                id: bandArea
                                                hoverEnabled: true
                                                cursorShape: Qt.SizeVerCursor

                                                function applyY(my) {
                                                    const t = 1 - Math.max(0, Math.min(1, (my - trackBox.pad) / trackBox.usableH));
                                                    const db = EqService.minGain + t * (EqService.maxGain - EqService.minGain);
                                                    EqService.setBand(bandItem.index, db);
                                                }

                                                onContainsMouseChanged: {
                                                    if (containsMouse || pressed)
                                                        eqSec.activeBand = bandItem.index;
                                                    else if (eqSec.activeBand === bandItem.index)
                                                        eqSec.activeBand = -1;
                                                }
                                                onPressed: mouse => {
                                                    eqSec.activeBand = bandItem.index;
                                                    applyY(mouse.y);
                                                }
                                                onPositionChanged: mouse => {
                                                    if (pressed)
                                                        applyY(mouse.y);
                                                }
                                                onReleased: {
                                                    if (!containsMouse && eqSec.activeBand === bandItem.index)
                                                        eqSec.activeBand = -1;
                                                }
                                                onDoubleClicked: EqService.setBand(bandItem.index, 0)
                                                onStepped: steps => {
                                                    eqSec.activeBand = bandItem.index;
                                                    EqService.stepBand(bandItem.index, steps);
                                                }
                                            }
                                        }

                                        UiText {
                                            id: freqText
                                            anchors.bottom: parent.bottom
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: EqService.bandLabels[bandItem.index]
                                            color: bandItem.hovered ? Theme.colFg : Theme.colMuted
                                            font.pixelSize: 9
                                            font.weight: bandItem.hovered ? Font.Bold : Font.Medium
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                CardRow {
                    height: eqBtnRow.implicitHeight

                    Row {
                        id: eqBtnRow
                        width: parent.width
                        spacing: 6

                        ActionButton {
                            label: "Presets"
                            expandable: true
                            expanded: eqSec.presetsOpen
                            onClicked: {
                                eqSec.saveOpen = false;
                                eqSec.presetsOpen = !eqSec.presetsOpen;
                            }
                        }

                        ActionButton {
                            label: "Save"
                            onClicked: {
                                eqSec.presetsOpen = false;
                                eqSec.saveOpen = !eqSec.saveOpen;
                                if (eqSec.saveOpen) {
                                    presetInput.text = "";
                                    Qt.callLater(() => {
                                        if (eqSec.saveOpen)
                                            presetInput.forceActiveFocus();
                                    });
                                } else {
                                    root.focusCard();
                                }
                            }
                        }

                        ActionButton {
                            visible: !EqService.isFlat
                            label: "Reset"
                            onClicked: EqService.resetFlat()
                        }
                    }
                }
            }
        }

        InlineDrawer {
            open: eqSec.eqOpen && eqSec.saveOpen
            contentHeight: saveRow.implicitHeight + 8

            CardRow {
                y: 8
                height: saveRow.implicitHeight

                Row {
                    id: saveRow
                    width: parent.width
                    spacing: 6

                    Rectangle {
                        width: Math.max(0, parent.width - saveConfirmBtn.width - 6)
                        height: Theme.buttonHeight
                        radius: Theme.radiusMd
                        color: Theme.colCrust
                        border.width: 1.5
                        border.color: presetInput.activeFocus ? Theme.colHov : Theme.colSurfaceHi

                        TextInput {
                            id: presetInput
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            verticalAlignment: Text.AlignVCenter
                            color: Theme.colFg
                            selectionColor: Theme.colHov
                            selectedTextColor: Theme.colBg
                            clip: true
                            font {
                                family: Theme.fontFamily
                                pixelSize: Theme.textSize
                                weight: Font.Medium
                            }
                            Keys.onReturnPressed: eqSec.submitSave()
                            Keys.onEnterPressed: eqSec.submitSave()
                            Keys.onEscapePressed: {
                                eqSec.saveOpen = false;
                                root.focusCard();
                            }

                            UiText {
                                anchors.fill: parent
                                verticalAlignment: Text.AlignVCenter
                                visible: presetInput.text.length === 0
                                text: "Preset name"
                                color: Theme.colMuted
                                font.weight: Font.Medium
                            }
                        }
                    }

                    ActionButton {
                        id: saveConfirmBtn
                        label: "Save"
                        primary: true
                        onClicked: eqSec.submitSave()
                    }
                }
            }
        }

        InlineDrawer {
            open: eqSec.eqOpen && eqSec.presetsOpen
            contentHeight: presetList.implicitHeight + 6

            CardList {
                id: presetList
                y: 6
                indent: 0

                Repeater {
                    model: EqService.allPresets

                    CardListRow {
                        required property var modelData
                        label: modelData.name
                        active: EqService.activePreset === modelData.name
                        status: modelData.custom ? "custom" : ""
                        onClicked: {
                            EqService.applyPreset(modelData.name);
                            eqSec.presetsOpen = false;
                        }

                        HoverSurface {
                            id: delBtn
                            visible: modelData.custom
                            width: 20
                            height: 20
                            radius: Theme.radiusSm
                            hoverFill: Theme.colRedBg
                            onClicked: EqService.deleteCustomPreset(modelData.name)

                            Icon {
                                anchors.centerIn: parent
                                name: "close"
                                size: 12
                                strokeWidth: Theme.iconListStroke
                                color: delBtn.hovered ? Theme.colRed : Theme.colMuted
                            }
                        }
                    }
                }
            }
        }
    }

    component DeviceSection: CardSection {
        id: sec
        property string title: ""
        property string kind: "output"
        property PwNode currentNode: null
        property PwNode volumeNode: currentNode
        property var nodes: []
        property bool listOpen: false
        signal picked(PwNode node)

        CardHeader {
            text: sec.title
        }

        ChannelRow {
            node: sec.volumeNode
            label: AudioService.deviceLabel(sec.currentNode)
            kind: sec.kind
            pickable: sec.nodes.length > 1
            expanded: sec.listOpen
            onToggled: sec.listOpen = !sec.listOpen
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
                radius: height / 2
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
            onWheeled: steps => AudioService.stepVolume(chan.node, steps)
        }
    }
}
