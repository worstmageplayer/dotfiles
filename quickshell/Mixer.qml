import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import "./"

PanelWindow {
    id: root

    required property var bar
    required property Item anchorItem

    readonly property real ph: bar.implicitHeight
    readonly property real pcy: -ph / 2
    readonly property real gap: 12
    readonly property real blendMax: 36
    readonly property real cardRadius: 28
    readonly property real cardPower: 3
    readonly property real cardW: 360
    readonly property real cardH: Math.max(40, content.implicitHeight)

    property bool isOpen: false
    property bool cardOn: false
    property bool cardVis: false
    property bool wasConn: false
    property real clock: 0
    property real rowsAt: 0
    property real cardX: 0
    property var sp: makeSprings()
    property vector4d cardGeo: Qt.vector4d(0, 0, 0, 0)
    property real blend: 0
    property real reveal: 0
    property real grow: 0
    property real winH: 0
    property bool idle: false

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
    readonly property int lastVi: inputBase + (source !== null ? 1 + inListCount : 0)

    screen: bar.screen
    visible: cardVis
    color: "transparent"
    surfaceFormat.opaque: false
    anchors {
        top: true
        left: true
        right: true
    }
    margins.top: ph
    implicitHeight: gap + winH + 48
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-mixer"
    WlrLayershell.keyboardFocus: isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region {
        item: cardItem
    }

    onCardHChanged: {
        if (cardH > winH)
            winH = cardH;
        if (cardOn) {
            sp.ch.t = cardH;
            idle = false;
        }
    }

    PwObjectTracker {
        objects: [root.sink, root.source].concat(root.sinks.filter(s => s !== root.sink)).concat(root.sources.filter(s => s !== root.source)).concat(root.streams).filter(o => o)
    }

    HyprlandFocusGrab {
        id: grab
        windows: [root, root.bar]
        onCleared: root.close()
    }

    FrameAnimation {
        running: root.cardVis && !root.idle
        onTriggered: root.step(frameTime)
    }

    function spring(x, k, c) {
        return { x: x, v: 0, t: x, k: k, c: c };
    }

    function makeSprings() {
        return {
            cw: spring(0, 170, 17),
            ch: spring(0, 110, 16),
            cy: spring(-6, 110, 15),
            cj: spring(0, 160, 22)
        };
    }

    function clamp01(v) {
        return Math.max(0, Math.min(1, v));
    }

    function lineAp(vi) {
        return cardOn ? clamp01((clock - rowsAt - 0.26 - Math.max(0, vi) * 0.024) / 0.18) : grow;
    }

    function lineOpacity(vi) {
        return lineAp(vi) * clamp01((reveal - 0.6) / 0.4);
    }

    function lineShift(vi) {
        return (1 - lineAp(vi)) * -8;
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

    function showCard() {
        if (!cardVis) {
            sp.cw.x = cardW * 0.86;
            sp.ch.x = ph * 0.7;
            sp.cy.x = -ph * 0.3;
            sp.cy.v = 0;
            sp.ch.v = 0;
            sp.cw.v = 0;
            sp.cj.x = 0;
            sp.cj.v = 0;
            wasConn = false;
            rowsAt = clock;
            winH = cardH;
        }
        cardOn = true;
        cardVis = true;
        idle = false;
        sp.cw.t = cardW;
        sp.ch.t = cardH;
        sp.cy.t = ph / 2 + gap;
        step(0);
    }

    function hideCard() {
        if (!cardOn)
            return;
        cardOn = false;
        idle = false;
        sp.cw.t = cardW * 0.86;
        sp.ch.t = ph * 0.7;
        sp.cy.t = -ph * 0.3;
    }

    function open() {
        if (isOpen)
            return;
        isOpen = true;
        outputListOpen = false;
        inputListOpen = false;
        const p = anchorItem.mapToItem(null, anchorItem.width / 2, 0);
        cardX = Math.max(cardW / 2 + 8, Math.min(bar.width - cardW / 2 - 8, p.x));
        showCard();
        grab.active = true;
        cardItem.forceActiveFocus();
    }

    function close() {
        if (!isOpen)
            return;
        isOpen = false;
        grab.active = false;
        hideCard();
    }

    function toggle() {
        if (isOpen)
            close();
        else
            open();
    }

    function step(rawDt) {
        const dt = Math.min(0.05, Math.max(0, rawDt));
        clock += dt;

        const n = Math.max(1, Math.ceil(dt / (1 / 240)));
        const h = dt / n;
        for (const key in sp) {
            const s = sp[key];
            for (let i = 0; i < n; i++) {
                const a = -s.k * (s.x - s.t) - s.c * s.v;
                s.v += a * h;
                s.x += s.v * h;
            }
        }

        if (!cardOn && cardVis && sp.cy.x < -ph * 0.3 + 2 && sp.ch.x < ph * 0.7 + 3)
            cardVis = false;

        const u = clamp01((sp.cy.x + ph * 0.3) / (ph * 0.8 + gap));
        const g = sp.cy.x - ph / 2;
        const bl = blendMax * clamp01(1 - g / gap);

        const conn = cardVis && bl > 2 * Math.max(g, 0) + 0.5;
        const mom = Math.min(1.6, 0.45 + Math.abs(sp.cy.v) / 380);
        if (wasConn && !conn && cardVis)
            sp.cj.v += 40 * mom;
        if (!wasConn && conn && !cardOn)
            sp.cj.v -= 30 * mom;
        wasConn = conn;
        if (!cardVis) {
            sp.cj.x = 0;
            sp.cj.v = 0;
        }

        const cw = Math.max(0, sp.cw.x - sp.cj.x * 1.6);
        const ch = Math.max(0, sp.ch.x + sp.cj.x);
        const ctop = pcy + sp.cy.x;

        cardGeo = Qt.vector4d(cardX, ctop + ch / 2, cw, ch);
        blend = Math.max(0, bl) * clamp01((ctop + ch) / gap);
        reveal = u;
        grow = clamp01((ch - 20) / ((cardH - 20) || 1));

        if (cardH < winH && Math.abs(sp.ch.x - cardH) < 1)
            winH = cardH;
        if (cardOn && clock - rowsAt > 0.5 + 0.024 * (lastVi + 1) && Object.values(sp).every(s => Math.abs(s.x - s.t) < 0.05 && Math.abs(s.v) < 0.05))
            idle = true;
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.cardVis
        fragmentShader: Qt.resolvedUrl("launcher/shaders/launcher_mask.frag.qsb?mixer=1")

        property vector2d area: Qt.vector2d(width, height)
        property vector4d pill: Qt.vector4d(width / 2, root.pcy, width + root.ph * 8, root.ph)
        property vector4d card: root.cardGeo
        property vector4d sel: Qt.vector4d(0, 0, 0, 0)
        property vector4d shape: Qt.vector4d(0, root.cardRadius, root.cardPower, 2)
        property vector4d f0: Qt.vector4d(0, 0, 0, 0)
        property vector4d f1: Qt.vector4d(0, 0, 0, 0)
        property vector4d f2: Qt.vector4d(0, 0, 0, 0)
        property vector4d f3: Qt.vector4d(0, 0, 0, 0)
        property vector4d f4: Qt.vector4d(0, 0, 0, 0)
        property vector4d f5: Qt.vector4d(0, 0, 0, 0)
        property vector4d f6: Qt.vector4d(0, 0, 0, 0)
        property vector4d f7: Qt.vector4d(0, 0, 0, 0)
        property vector4d fr0: Qt.vector4d(0, 0, 0, 0)
        property vector4d fr1: Qt.vector4d(0, 0, 0, 0)
        property vector4d ff0: Qt.vector4d(1, 1, 1, 1)
        property vector4d ff1: Qt.vector4d(1, 1, 1, 1)
        property vector4d tint: Qt.vector4d(Theme.colBg.r, Theme.colBg.g, Theme.colBg.b, 1)
        property real pillOn: 1
        property real cardOn: root.cardVis && root.cardGeo.w > 1 ? 1 : 0
        property real selOn: 0
        property real blend: root.blend
        property real fallN: 0
        property real bodyLevel: 1
        property real selLevel: 0
    }

    Item {
        id: cardItem
        visible: root.cardVis
        x: root.cardGeo.x - root.cardGeo.z / 2
        y: root.cardGeo.y - root.cardGeo.w / 2
        width: root.cardGeo.z
        height: root.cardGeo.w
        clip: true
        focus: true
        Keys.onEscapePressed: root.close()

        Column {
            id: content
            x: (cardItem.width - root.cardW) / 2
            width: root.cardW
            topPadding: 6
            bottomPadding: 6

            Column {
                width: root.cardW
                leftPadding: 16
                rightPadding: 16
                topPadding: 10
                bottomPadding: 12

                Header {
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

                        Device {
                            required property var modelData
                            required property int index
                            node: modelData
                            activeNode: root.sink
                            vi: 2 + index
                            onPicked: {
                                if (root.sink?.id !== modelData.id)
                                    Pipewire.preferredDefaultAudioSink = modelData;
                                root.outputListOpen = false;
                            }
                        }
                    }
                }
            }

            Rectangle {
                visible: root.streams.length > 0
                width: root.cardW
                height: 1
                color: Theme.colSurface
            }

            Column {
                visible: root.streams.length > 0
                width: root.cardW
                leftPadding: 16
                rightPadding: 16
                topPadding: 10
                bottomPadding: 12

                Header {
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

            Rectangle {
                visible: root.source !== null
                width: root.cardW
                height: 1
                color: Theme.colSurface
            }

            Column {
                visible: root.source !== null
                width: root.cardW
                leftPadding: 16
                rightPadding: 16
                topPadding: 10
                bottomPadding: 12

                Header {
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

                        Device {
                            required property var modelData
                            required property int index
                            node: modelData
                            activeNode: root.source
                            vi: root.inputBase + 2 + index
                            onPicked: {
                                if (root.source?.id !== modelData.id)
                                    Pipewire.preferredDefaultAudioSource = modelData;
                                root.inputListOpen = false;
                            }
                        }
                    }
                }
            }
        }
    }

    component Header: Text {
        id: hdr
        property int vi: 0
        width: root.cardW - 32
        height: 24
        leftPadding: 42
        bottomPadding: 2
        verticalAlignment: Text.AlignVCenter
        color: Theme.colSubtle
        font {
            family: Theme.fontFamily
            pixelSize: 12
            bold: true
        }
        opacity: root.lineOpacity(hdr.vi)
        transform: Translate {
            y: root.lineShift(hdr.vi)
        }
    }

    component Channel: Item {
        id: chan
        property PwNode node: null
        property string label: ""
        property string kind: "output"
        property string letter: ""
        property color tileColor: "transparent"
        property bool pickable: false
        property bool expanded: false
        property int vi: 0
        signal toggled()
        readonly property bool live: node !== null && node.audio !== null
        readonly property real vol: live && !isNaN(node.audio.volume) ? node.audio.volume : 0
        readonly property int volPct: Math.round(vol * 100)
        readonly property bool muted: live ? Boolean(node.audio.muted) : false

        function setVolume(v) {
            if (chan.live)
                chan.node.audio.volume = root.clamp01(v);
        }

        width: root.cardW - 32
        height: Math.max(32, midCol.implicitHeight) + 12
        opacity: root.lineOpacity(chan.vi)
        transform: Translate {
            y: root.lineShift(chan.vi)
        }

        Rectangle {
            x: -4
            width: 32
            height: 32
            radius: 9
            anchors.verticalCenter: parent.verticalCenter
            color: muteArea.containsMouse ? Theme.colSurface : "transparent"

            Rectangle {
                visible: chan.kind === "app"
                anchors.centerIn: parent
                width: 24
                height: 24
                radius: 7
                color: chan.muted ? Theme.colSurface : chan.tileColor

                Text {
                    anchors.centerIn: parent
                    text: chan.letter
                    color: chan.muted ? Theme.colMuted : Theme.colBg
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

            Text {
                visible: chan.kind !== "app"
                anchors.centerIn: parent
                text: chan.kind === "input" ? (chan.muted ? "\uf131" : "\uf130") : Volume.iconFor(chan.volPct, chan.muted)
                color: chan.muted ? Theme.colRed : (muteArea.containsMouse ? Theme.colFg : Theme.colSubtle)
                font {
                    family: Theme.fontFamily
                    pixelSize: 18
                }
            }

            MouseArea {
                id: muteArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (chan.live)
                        chan.node.audio.muted = !chan.muted;
                }
            }
        }

        Column {
            id: midCol
            x: 42
            width: parent.width - 42
            anchors.verticalCenter: parent.verticalCenter
            spacing: 7

            Item {
                id: topRow
                width: parent.width
                height: Math.max(nameText.implicitHeight, valueText.implicitHeight)

                Row {
                    id: nameRow
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    readonly property real maxW: Math.max(0, topRow.width - valueText.implicitWidth - 10)

                    Text {
                        id: nameText
                        width: Math.min(implicitWidth, Math.max(0, nameRow.maxW - (chan.pickable ? chevText.implicitWidth + 6 : 0)))
                        text: chan.label
                        elide: Text.ElideRight
                        color: chan.pickable && nameArea.containsMouse ? Theme.colHov : Theme.colFg
                        font {
                            family: Theme.fontFamily
                            pixelSize: 13
                            bold: true
                        }
                    }

                    Text {
                        id: chevText
                        visible: chan.pickable
                        anchors.verticalCenter: parent.verticalCenter
                        text: chan.expanded ? "\uf077" : "\uf078"
                        color: Theme.colSubtle
                        font {
                            family: Theme.fontFamily
                            pixelSize: 10
                        }
                    }
                }

                MouseArea {
                    id: nameArea
                    anchors.fill: nameRow
                    enabled: chan.pickable
                    hoverEnabled: chan.pickable
                    cursorShape: chan.pickable ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: chan.toggled()
                }

                Text {
                    id: valueText
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: chan.volPct + "%"
                    color: chan.muted ? Theme.colMuted : Theme.colSubtle
                    font {
                        family: Theme.fontFamily
                        pixelSize: 12
                        weight: Font.Medium
                        features: ({ "tnum": 1 })
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 6
                radius: 3
                color: Theme.colSurface

                Rectangle {
                    width: parent.width * root.clamp01(chan.vol)
                    height: parent.height
                    radius: 3
                    color: chan.muted ? Theme.colMuted : (sliderArea.containsMouse || sliderArea.pressed ? Qt.lighter(Theme.colHov, 1.06) : Theme.colHov)
                    Behavior on color {
                        ColorAnimation {
                            duration: 150
                        }
                    }
                }

                MouseArea {
                    id: sliderArea
                    anchors.fill: parent
                    anchors.topMargin: -6
                    anchors.bottomMargin: -6
                    hoverEnabled: true
                    cursorShape: Qt.SizeHorCursor
                    property real wheelAcc: 0
                    onPressed: mouse => chan.setVolume(mouse.x / width)
                    onPositionChanged: mouse => {
                        if (pressed)
                            chan.setVolume(mouse.x / width);
                    }
                    onWheel: wheel => {
                        wheelAcc += wheel.angleDelta.y;
                        const steps = Math.trunc(wheelAcc / 120);
                        if (steps !== 0) {
                            wheelAcc -= steps * 120;
                            chan.setVolume(chan.vol + steps * 0.02);
                        }
                    }
                }
            }
        }
    }

    component Device: Rectangle {
        id: dev
        property PwNode node: null
        property PwNode activeNode: null
        property int vi: 0
        signal picked()
        readonly property bool active: activeNode !== null && node !== null && activeNode.id === node.id

        width: root.cardW - 32 - 38
        height: 30
        radius: 8
        color: devArea.containsMouse ? Theme.colSurface : "transparent"
        opacity: root.lineOpacity(dev.vi)
        transform: Translate {
            y: root.lineShift(dev.vi)
        }

        Rectangle {
            x: 8
            width: 12
            height: 12
            radius: 6
            anchors.verticalCenter: parent.verticalCenter
            color: "transparent"
            border.width: 1.5
            border.color: dev.active ? Theme.colHov : Theme.colMuted

            Rectangle {
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                visible: dev.active
                color: Theme.colHov
            }
        }

        Text {
            x: 32
            width: parent.width - 40
            anchors.verticalCenter: parent.verticalCenter
            text: root.deviceLabel(dev.node)
            elide: Text.ElideRight
            color: dev.active ? Theme.colFg : Theme.colSubtle
            font {
                family: Theme.fontFamily
                pixelSize: 12
                bold: true
            }
        }

        MouseArea {
            id: devArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: dev.picked()
        }
    }
}
