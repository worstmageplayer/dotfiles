import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs

PanelWindow {
    id: root

    required property var bar
    property Item anchorItem: null
    property real cardW: Theme.cardWidth
    property bool trackContentHeight: false
    default property alias contentData: content.data

    readonly property real ph: bar.implicitHeight
    readonly property real pcy: -ph / 2
    readonly property real gap: Theme.cardGap
    readonly property real blendMax: 36
    readonly property real closeBlendMax: 28
    readonly property real cardRadius: Theme.cardRadius
    readonly property real cardPower: 3
    readonly property real cardH: Math.max(40, content.implicitHeight)

    property bool isOpen: false
    property bool cardOn: false
    property bool cardVis: false
    property bool budding: false
    property bool openingFromClosed: false
    property int maxVi: 0
    property real clock: 0
    property real closeAt: 0
    property real closeClock: 0
    property real closeStartBlend: 0
    property real rowsReady: -1
    property real moduleX: 0
    property real cardX: 0
    property real curRadius: cardRadius
    property real curPower: cardPower
    property real closeStartTop: 0
    property real closeDist: 0
    property real closeDur: 0
    property real closeW: 0
    property real closeH: 0
    property real closeX: 0
    property var sp: makeSprings()
    property vector4d cardGeo: Qt.vector4d(0, 0, 0, 0)
    property real blend: 0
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
        if (!cardOn || budding)
            return;
        sp.ch.t = cardH;
        if (!openingFromClosed)
            setDefaultSprings();
        if (!openingFromClosed && trackContentHeight && Math.abs(sp.cy.x - sp.cy.t) < 1 && Math.abs(sp.cy.v) < 5) {
            sp.ch.x = cardH;
            sp.ch.v = 0;
            step(0);
        } else {
            idle = false;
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

    function noteRevealIndex(vi) {
        if (vi > maxVi)
            maxVi = vi;
    }

    function spring(x, k, c) {
        return { x: x, v: 0, t: x, k: k, c: c };
    }

    function makeSprings() {
        return {
            cw: spring(0, 170, 17),
            ch: spring(0, 110, 16),
            cy: spring(-22, 110, 15)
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

    function setOpenSprings() {
        sp.cw.k = 290;
        sp.cw.c = 28.5;
        sp.ch.k = 310;
        sp.ch.c = 29.5;
        sp.cy.k = 220;
        sp.cy.c = 23;
    }

    function clamp01(v) {
        return Math.max(0, Math.min(1, v));
    }

    function lineAp(vi) {
        if (rowsReady < 0)
            return 0;
        const t = cardOn ? clock : closeClock;
        return clamp01((t - rowsReady - Math.max(0, vi) * 0.018) / 0.12);
    }

    function lineOpacity(vi) {
        return lineAp(vi);
    }

    function lineShift(vi) {
        return (1 - lineAp(vi)) * -8;
    }

    function showCard() {
        sp.cw.x = 24;
        sp.cw.v = 0;
        sp.cw.t = 30;
        sp.cw.k = 145;
        sp.cw.c = 19;
        sp.ch.x = 35;
        sp.ch.v = 0;
        sp.ch.t = 44;
        sp.ch.k = 145;
        sp.ch.c = 19;
        sp.cy.x = -22;
        sp.cy.v = 0;
        sp.cy.t = gap;
        sp.cy.k = 400;
        sp.cy.c = 30;
        budding = true;
        openingFromClosed = true;
        rowsReady = -1;
        winH = cardH;
        cardOn = true;
        cardVis = true;
        idle = false;
        step(0);
    }

    function hideCard() {
        if (!cardOn)
            return;
        cardOn = false;
        budding = false;
        openingFromClosed = false;
        closeAt = clock;
        closeClock = clock;
        closeStartBlend = blend;
        closeW = Math.max(1, cardGeo.z);
        closeH = Math.max(1, cardGeo.w);
        closeX = cardGeo.x;
        closeStartTop = cardGeo.y - closeH / 2;
        closeDist = Math.max(0, closeStartTop + closeH);
        closeDur = Math.min(closeDist / 700, 0.115 + 0.00025 * closeDist);
        idle = false;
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

        if (!cardOn) {
            const p = closeDur > 0 ? clamp01((clock - closeAt) / closeDur) : 1;
            if (p >= 1) {
                cardVis = false;
                blend = 0;
                idle = true;
                return;
            }
            const top = closeStartTop - closeDist * (1 - Math.pow(1 - p, 1.35));
            cardGeo = Qt.vector4d(closeX, top + closeH / 2, closeW, closeH);
            const ramp = clamp01((clock - closeAt) / 0.075);
            const smooth = ramp * ramp * (3 - 2 * ramp);
            const k = closeStartBlend + (closeBlendMax - closeStartBlend) * smooth;
            blend = k * clamp01(1 - top / gap) * clamp01((top + closeH) / Math.max(1, curRadius));
            return;
        }

        const n = Math.max(1, Math.ceil(dt / (1 / 240)));
        const h = dt / n;
        for (let i = 0; i < n; i++) {
            for (const key in sp) {
                const s = sp[key];
                const a = -s.k * (s.x - s.t) - s.c * s.v;
                s.v += a * h;
                s.x += s.v * h;
            }
            if (budding && sp.cy.x >= -14) {
                budding = false;
                sp.cw.t = cardW;
                sp.ch.t = cardH;
                setOpenSprings();
            }
        }

        const cw = Math.max(0, sp.cw.x);
        const ch = Math.max(0, sp.ch.x);
        const ctop = sp.cy.x;
        const cx = Math.max(cw / 2 + 8, Math.min(bar.width - cw / 2 - 8, moduleX));

        if (rowsReady < 0 && !budding && cw >= cardW * 0.9 && ch >= cardH * 0.85)
            rowsReady = clock;

        const m = Math.min(cw, ch);
        const span = Math.max(1, Math.min(160, Math.min(cardW, cardH) - 2 * cardRadius));
        const q = clamp01((m - 2 * cardRadius) / span);
        curRadius = m / 2 * (1 - q) + cardRadius * q;
        curPower = 2 + q;

        cardGeo = Qt.vector4d(cx, ctop + ch / 2, cw, ch);
        blend = blendMax * clamp01(1 - ctop / gap) * clamp01((ctop + ch) / gap);

        if (openingFromClosed && !budding && rowsReady >= 0 && Math.abs(sp.cw.x - sp.cw.t) < 1 && Math.abs(sp.ch.x - sp.ch.t) < 1 && Math.abs(sp.cy.x - sp.cy.t) < 1) {
            openingFromClosed = false;
            setDefaultSprings();
        }
        if (cardH < winH && Math.abs(sp.ch.x - cardH) < 1)
            winH = cardH;
        const settled = Object.values(sp).every(s => Math.abs(s.x - s.t) < 0.05 && Math.abs(s.v) < 0.05);
        if (rowsReady >= 0 && clock - rowsReady > 0.16 + 0.018 * (maxVi + 1) && settled)
            idle = true;
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.cardVis
        fragmentShader: Qt.resolvedUrl("shaders/card_mask.frag.qsb")

        property vector2d area: Qt.vector2d(width, height)
        property vector4d pill: Qt.vector4d(width / 2, root.pcy, width + root.ph * 8, root.ph)
        property vector4d card: root.cardGeo
        property vector4d shape: Qt.vector4d(0, root.curRadius, root.curPower, 2)
        property vector4d tint: Qt.vector4d(Theme.colBg.r, Theme.colBg.g, Theme.colBg.b, 1)
        property real cardOn: root.cardVis && root.cardGeo.w > 1 ? 1 : 0
        property real blend: root.blend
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
            readonly property var cardHost: root
            x: (root.cardX - root.cardW / 2) - cardItem.x
            width: root.cardW
            topPadding: 6
            bottomPadding: 6
        }
    }
}
