import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "./"

PanelWindow {
    id: root

    required property var bar
    property Item anchorItem: null
    property real cardW: 360
    property int lastVi: 0
    property bool syncHeightWhenOpen: false
    default property alias contentData: content.data

    readonly property real ph: bar.implicitHeight
    readonly property real pcy: -ph / 2
    readonly property real gap: 12
    readonly property real blendMax: 36
    readonly property real cardRadius: 28
    readonly property real cardPower: 3
    readonly property real cardH: Math.max(40, content.implicitHeight)

    property bool isOpen: false
    property bool cardOn: false
    property bool cardVis: false
    property bool wasConn: false
    property real clock: 0
    property real rowsAt: 0
    property real rowsReady: -1
    property real moduleX: 0
    property real cardX: 0
    property real curRadius: cardRadius
    property real curPower: cardPower
    property bool openingFromClosed: false
    property var sp: makeSprings()
    property vector4d cardGeo: Qt.vector4d(0, 0, 0, 0)
    property real blend: 0
    property real reveal: 0
    property real grow: 0
    property real winH: 0
    property bool idle: false

    signal cardOpened()
    signal cardClosed()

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
    implicitHeight: Math.max(560, gap + winH + 48)
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-card"
    WlrLayershell.keyboardFocus: isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region {
        item: cardItem
    }

    onCardHChanged: {
        if (cardH > winH)
            winH = cardH;
        if (cardOn) {
            sp.ch.t = cardH;
            if (!openingFromClosed)
                setDefaultSprings();
            if (syncHeightWhenOpen && Math.abs(sp.cy.x - sp.cy.t) < 1 && Math.abs(sp.cy.v) < 5) {
                sp.ch.x = cardH;
                sp.ch.v = 0;
                step(0);
            } else {
                idle = false;
            }
        }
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

    function setDefaultSprings() {
        sp.cw.k = 170;
        sp.cw.c = 17;
        sp.ch.k = 110;
        sp.ch.c = 16;
        sp.cy.k = 110;
        sp.cy.c = 15;
    }

    function clamp01(v) {
        return Math.max(0, Math.min(1, v));
    }

    function lineAp(vi) {
        if (!cardOn)
            return grow;
        if (rowsReady < 0)
            return 0;
        return clamp01((clock - rowsReady - Math.max(0, vi) * 0.018) / 0.12);
    }

    function lineOpacity(vi) {
        return lineAp(vi) * clamp01((reveal - 0.6) / 0.4);
    }

    function lineShift(vi) {
        return (1 - lineAp(vi)) * -8;
    }

    function showCard() {
        if (!cardVis) {
            sp.cw.x = 24;
            sp.ch.x = 24;
            sp.cy.x = -12;
            sp.cw.k = 145;
            sp.cw.c = 19;
            sp.ch.k = 185;
            sp.ch.c = 21;
            sp.cy.k = 220;
            sp.cy.c = 22;
            sp.cy.v = 0;
            sp.ch.v = 0;
            sp.cw.v = 0;
            sp.cj.x = 0;
            sp.cj.v = 0;
            wasConn = false;
            rowsAt = clock;
            rowsReady = -1;
            openingFromClosed = true;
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
        openingFromClosed = false;
        idle = false;
        setDefaultSprings();
        sp.cw.t = cardW * 0.86;
        sp.ch.t = ph * 0.7;
        sp.cy.t = -ph * 0.3;
    }

    function open(anchor) {
        const target = anchor || anchorItem;
        if (!target || isOpen)
            return;
        if (bar.activeCard && bar.activeCard !== root)
            bar.activeCard.close();
        bar.activeCard = root;
        isOpen = true;
        cardOpened();
        const p = target.mapToItem(null, target.width / 2, 0);
        moduleX = p.x;
        cardX = Math.max(cardW / 2 + 8, Math.min(bar.width - cardW / 2 - 8, p.x));
        showCard();
        grab.active = true;
        cardItem.forceActiveFocus();
    }

    function close() {
        if (!isOpen)
            return;
        isOpen = false;
        if (bar.activeCard === root)
            bar.activeCard = null;
        grab.active = false;
        hideCard();
        cardClosed();
    }

    function toggle(anchor) {
        if (isOpen)
            close();
        else
            open(anchor);
    }

    function focusCard() {
        if (isOpen)
            cardItem.forceActiveFocus();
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
        const cx = Math.max(cw / 2 + 8, Math.min(bar.width - cw / 2 - 8, moduleX));

        if (cardOn && rowsReady < 0 && clock - rowsAt >= 0.11 && cw >= cardW * 0.85)
            rowsReady = clock;

        const m = Math.min(cw, ch);
        const span = Math.max(1, Math.min(160, Math.min(cardW, cardH) - 2 * cardRadius));
        const q = clamp01((m - 2 * cardRadius) / span);
        curRadius = m / 2 * (1 - q) + cardRadius * q;
        curPower = 2 + q;

        cardGeo = Qt.vector4d(cx, ctop + ch / 2, cw, ch);
        blend = Math.max(0, bl) * clamp01((ctop + ch) / gap);
        reveal = u;
        grow = clamp01((ch - 20) / ((cardH - 20) || 1));

        if (cardOn && openingFromClosed && rowsReady >= 0 && Math.abs(sp.cw.x - sp.cw.t) < 1 && Math.abs(sp.ch.x - sp.ch.t) < 1 && Math.abs(sp.cy.x - sp.cy.t) < 1) {
            openingFromClosed = false;
            setDefaultSprings();
        }
        if (cardH < winH && Math.abs(sp.ch.x - cardH) < 1)
            winH = cardH;
        const settled = Object.values(sp).every(s => Math.abs(s.x - s.t) < 0.05 && Math.abs(s.v) < 0.05);
        if (cardOn && rowsReady >= 0 && clock - rowsReady > 0.16 + 0.018 * (lastVi + 1) && settled)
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
        property vector4d shape: Qt.vector4d(0, root.curRadius, root.curPower, 2)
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
            x: (root.cardX - root.cardW / 2) - cardItem.x
            width: root.cardW
            topPadding: 6
            bottomPadding: 6
        }
    }
}
