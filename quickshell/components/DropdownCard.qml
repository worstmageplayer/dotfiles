import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs

PanelWindow {
    id: root

    required property var bar
    default property alias pagesData: pageHost.data

    property var activePage: null
    property var exitingPage: null
    property var pendingPage: null

    readonly property Item activeAnchor: activePage ? activePage.anchorItem : null
    readonly property real cardW: activePage ? activePage.cardW : Theme.cardWidth
    readonly property real ph: bar.implicitHeight
    readonly property real gap: Theme.cardGap
    readonly property real blendMax: 36
    readonly property real closeBlendMax: 28
    readonly property real cardRadius: Theme.cardRadius
    readonly property real activeContentH: activePage ? activePage.pageHeight : 40
    readonly property real maxCardH: root.height > 0 ? Math.max(120, root.height - gap - 16) : Math.max(40, activeContentH)
    readonly property real cardH: Math.min(Math.max(40, activeContentH), maxCardH)
    readonly property real revealFade: Theme.revealFade
    readonly property real revealPerPx: Theme.revealPerPx
    readonly property real budStartTop: -22
    readonly property real budReleaseTop: -14
    readonly property var presets: ({
        settle: { cw: [170, 17], ch: [110, 16], cy: [110, 15], cx: [270, 27.5] },
        bud:    { cw: [145, 19], ch: [145, 19], cy: [400, 30], cx: [270, 27.5] },
        grow:   { cw: [290, 28.5], ch: [310, 29.5], cy: [220, 23], cx: [270, 27.5] },
        morph:  { cw: [290, 28.5], ch: [260, 26.5], cy: [220, 23], cx: [270, 27.5] }
    })

    property string phase: "closed"
    property bool isOpen: false
    property bool idle: true
    property bool revealed: false
    property real clock: 0
    property real revealClock: 0
    property real rowsReady: -1
    property real moduleX: 0
    property real cardX: 0
    property real curRadius: cardRadius
    property real curPower: 3
    property var sp: ({ cw: spring(0), ch: spring(0), cy: spring(budStartTop), cx: spring(0) })
    property var shove: null
    property vector4d cardGeo: Qt.vector4d(0, 0, 0, 0)
    property real blend: 0

    // Option A: inside-card directional slide + crossfade state
    property bool morphing: false
    property real morphClock: 0
    property int morphDir: 1
    property real morphOutOpacity: 1

    readonly property bool shown: phase !== "closed"

    screen: bar.screen
    visible: shown
    color: "transparent"
    surfaceFormat.opaque: false
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    margins.top: ph
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-card"
    WlrLayershell.keyboardFocus: isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region {
        item: cardItem
    }

    onWidthChanged: {
        if (shown)
            Qt.callLater(syncAnchor);
    }

    onCardWChanged: {
        if (shown)
            Qt.callLater(syncAnchor);
    }

    onCardHChanged: {
        if (phase !== "grow" && phase !== "open" && phase !== "morph")
            return;
        sp.ch.t = cardH;
        if (phase === "open" && !morphing && Math.abs(cardH - sp.ch.x) < 24 && Math.abs(sp.cy.x - sp.cy.t) < 1 && Math.abs(sp.cy.v) < 5 && Math.abs(sp.cx.x - sp.cx.t) < 1) {
            sp.ch.x = cardH;
            sp.ch.v = 0;
            step(0);
        } else {
            idle = false;
        }
    }

    Connections {
        target: root.bar
        enabled: root.shown
        function onWidthChanged() {
            Qt.callLater(root.syncAnchor);
        }
    }

    Connections {
        target: root.activeAnchor
        enabled: root.shown && target !== null
        function onXChanged() {
            Qt.callLater(root.syncAnchor);
        }
        function onWidthChanged() {
            Qt.callLater(root.syncAnchor);
        }
    }

    Connections {
        target: root.activeAnchor ? root.activeAnchor.parent : null
        enabled: root.shown && target !== null
        function onXChanged() {
            Qt.callLater(root.syncAnchor);
        }
        function onWidthChanged() {
            Qt.callLater(root.syncAnchor);
        }
    }

    HyprlandFocusGrab {
        id: grab
        windows: [root, root.bar]
        onCleared: root.close()
    }

    FrameAnimation {
        running: root.shown && !root.idle
        onTriggered: root.step(frameTime)
    }

    function spring(x) {
        return { x: x, v: 0, t: x, k: 0, c: 0 };
    }

    function usePreset(name) {
        const p = presets[name];
        for (const key in p) {
            sp[key].k = p[key][0];
            sp[key].c = p[key][1];
        }
    }

    function clamp01(v) {
        return Math.max(0, Math.min(1, v));
    }

    function clampedX(mx, w) {
        return Math.max(w / 2 + 8, Math.min(bar.width - w / 2 - 8, mx));
    }

    function anchorCenter(page) {
        const target = page ? page.anchorItem : null;
        if (!target)
            return moduleX;
        return target.mapToItem(null, target.width / 2, 0).x;
    }

    function revealOf(item) {
        if (revealed)
            return 1;
        if (rowsReady < 0 || !item.parent)
            return 0;
        const y = item.parent.mapToItem(pageHost, 0, item.y).y;
        return clamp01((revealClock - rowsReady - Math.max(0, y) * revealPerPx) / revealFade);
    }

    function clearExiting() {
        if (exitingPage) {
            exitingPage.animOpacity = 1;
            exitingPage.animSlideX = 0;
            exitingPage = null;
        }
        morphing = false;
    }

    function startBud() {
        clearExiting();
        if (activePage) {
            activePage.animOpacity = 1;
            activePage.animSlideX = 0;
        }
        sp.cw.x = 24;
        sp.cw.v = 0;
        sp.cw.t = 30;
        sp.ch.x = 35;
        sp.ch.v = 0;
        sp.ch.t = 44;
        sp.cy.x = budStartTop;
        sp.cy.v = 0;
        sp.cy.t = gap;
        sp.cx.x = cardX;
        sp.cx.v = 0;
        sp.cx.t = cardX;
        usePreset("bud");
        phase = "bud";
        revealed = false;
        rowsReady = -1;
        revealClock = clock;
        scroller.contentY = 0;
    }

    function startGrow() {
        sp.cw.t = cardW;
        sp.ch.t = cardH;
        sp.cy.t = gap;
        sp.cx.t = cardX;
        usePreset("grow");
        phase = "grow";
    }

    function reverseShove() {
        const p = clamp01((clock - shove.at) / shove.dur);
        if (activePage) {
            activePage.animOpacity = 1;
            activePage.animSlideX = 0;
        }
        sp.cw.x = shove.w;
        sp.cw.v = 0;
        sp.ch.x = shove.h;
        sp.ch.v = 0;
        sp.cy.x = cardGeo.y - shove.h / 2;
        sp.cy.v = -shove.dist * 1.35 * Math.pow(1 - p, 0.35) / shove.dur;
        sp.cx.x = shove.x;
        sp.cx.v = 0;
        sp.cx.t = cardX;
        if (rowsReady >= 0)
            rowsReady += clock - revealClock;
        revealClock = clock;
        shove = null;
        startGrow();
    }

    function startShove() {
        const w = Math.max(1, cardGeo.z);
        const h = Math.max(1, cardGeo.w);
        const top = cardGeo.y - h / 2;
        const dist = Math.max(0, top + h);
        shove = {
            at: clock,
            blend: blend,
            x: cardGeo.x,
            w: w,
            h: h,
            top: top,
            dist: dist,
            dur: Math.min(dist / 700, 0.115 + 0.00025 * dist)
        };
        phase = "closing";
    }

    function syncAnchor() {
        if (!shown || !activeAnchor || bar.width <= 0)
            return;
        const p = activeAnchor.mapToItem(null, activeAnchor.width / 2, 0);
        moduleX = p.x;
        cardX = clampedX(p.x, cardW);
        sp.cx.t = cardX;
        if (phase !== "morph") {
            sp.cx.x = cardX;
            sp.cx.v = 0;
        }
        if (phase === "closing" && shove) {
            shove.x = clampedX(moduleX, shove.w);
            stepShove();
        } else {
            step(0);
        }
    }

    function _beginPageBud(page) {
        activePage = page;
        const mx = anchorCenter(page);
        moduleX = mx;
        cardX = clampedX(mx, page.cardW);
        page.cardOpened();
        startBud();
        idle = false;
        step(0);
        cardItem.forceActiveFocus();
    }

    function _morphTo(page) {
        const prev = activePage;
        const prevMx = moduleX;
        const nextMx = anchorCenter(page);
        const nextCardX = clampedX(nextMx, page.cardW);
        const dir = nextMx >= prevMx ? 1 : -1;

        const curW = Math.max(24, cardGeo.z);
        const curH = Math.max(35, cardGeo.w);
        const curTop = cardGeo.y - cardGeo.w / 2;
        const curX = cardGeo.x;

        // Clean any older exiting page if scrubbing rapidly mid-crossfade
        if (exitingPage && exitingPage !== prev && exitingPage !== page) {
            exitingPage.animOpacity = 1;
            exitingPage.animSlideX = 0;
        }

        const outStartOp = prev ? prev.animOpacity : 1;
        phase = "morph";
        morphing = true;
        exitingPage = prev;
        activePage = page;

        if (prev)
            prev.cardClosed();
        page.cardOpened();

        moduleX = nextMx;
        cardX = nextCardX;

        // Lock current card geometry into springs so horizontal + height morph starts seamlessly
        sp.cw.x = curW;
        sp.cw.t = page.cardW;
        sp.ch.x = curH;
        sp.ch.t = cardH;
        sp.cy.x = curTop;
        sp.cy.t = gap;
        sp.cx.x = curX;
        sp.cx.t = nextCardX;
        usePreset("morph");

        revealed = true;
        rowsReady = clock;
        scroller.contentY = 0;

        morphDir = dir;
        morphClock = 0;
        morphOutOpacity = outStartOp;

        page.animOpacity = 0;
        page.animSlideX = -dir * 14;

        idle = false;
        step(0);
        cardItem.forceActiveFocus();
    }

    function open(page) {
        if (!page || !page.anchorItem)
            return;

        // Case 1: Already open on this page
        if (isOpen && activePage === page && pendingPage === null)
            return;

        // Case 2: Currently open on another page (or mid-handoff shove)
        if (isOpen) {
            if (phase === "closing") {
                pendingPage = page;
                return;
            }
            const prev = activePage;
            if (prev && prev.group === page.group) {
                _morphTo(page);
            } else {
                // Option 3 Hybrid: far jump across groups (e.g. Clock <-> right cluster)
                clearExiting();
                if (prev)
                    prev.cardClosed();
                pendingPage = page;
                startShove();
                idle = false;
            }
            return;
        }

        // Case 3: Opening from closed (or reversing an ongoing close shove on the same page)
        const sameClosing = phase === "closing" && shove && shove.dur > 0 && activePage === page;
        clearExiting();
        pendingPage = null;
        activePage = page;
        isOpen = true;
        const mx = anchorCenter(page);
        moduleX = mx;
        cardX = clampedX(mx, page.cardW);
        page.cardOpened();
        if (sameClosing)
            reverseShove();
        else
            startBud();
        idle = false;
        step(0);
        grab.active = true;
        cardItem.forceActiveFocus();
    }

    function close() {
        if (!isOpen)
            return;
        const hadPending = pendingPage !== null;
        pendingPage = null;
        clearExiting();
        isOpen = false;
        grab.active = false;
        if (activePage && !hadPending)
            activePage.cardClosed();
        startShove();
        idle = false;
    }

    function toggle(page) {
        if (isOpen && activePage === page && pendingPage === null)
            close();
        else
            open(page);
    }

    function focusCard() {
        if (isOpen)
            cardItem.forceActiveFocus();
    }

    function stepShove() {
        const s = shove;
        const p = s.dur > 0 ? clamp01((clock - s.at) / s.dur) : 1;
        if (p >= 1) {
            shove = null;
            blend = 0;
            if (activePage) {
                activePage.animOpacity = 1;
                activePage.animSlideX = 0;
            }
            if (pendingPage) {
                const next = pendingPage;
                pendingPage = null;
                _beginPageBud(next);
                return;
            }
            phase = "closed";
            activePage = null;
            idle = true;
            return;
        }
        const top = s.top - s.dist * (1 - Math.pow(1 - p, 1.35));
        cardGeo = Qt.vector4d(s.x, top + s.h / 2, s.w, s.h);
        const ramp = clamp01((clock - s.at) / 0.075);
        const smooth = ramp * ramp * (3 - 2 * ramp);
        const k = s.blend + (closeBlendMax - s.blend) * smooth;
        blend = k * clamp01(1 - top / gap) * clamp01((top + s.h) / Math.max(1, curRadius));
    }

    function stepMorphContent(dt) {
        if (!morphing)
            return;
        morphClock += dt;

        // Option D: No-dip bright crossfade + directional slide (moving with cursor)
        let outDone = true;
        if (exitingPage) {
            const outP = clamp01(morphClock / 0.11);
            const outEase = 1 - Math.pow(1 - outP, 3);
            exitingPage.animOpacity = morphOutOpacity * (1 - outP * outP);
            exitingPage.animSlideX = morphDir * 14 * outEase;
            if (outP >= 1) {
                exitingPage.animOpacity = 1;
                exitingPage.animSlideX = 0;
                exitingPage = null;
            } else {
                outDone = false;
            }
        }

        let inDone = true;
        if (activePage) {
            const inFadeP = clamp01(morphClock / 0.11);
            const inSlideP = clamp01(morphClock / 0.175);
            const inEase = 1 - Math.pow(1 - inSlideP, 3);
            activePage.animOpacity = 1 - Math.pow(1 - inFadeP, 2);
            activePage.animSlideX = -morphDir * 14 * (1 - inEase);
            if (inFadeP < 1 || inSlideP < 1)
                inDone = false;
        }

        if (outDone && inDone) {
            if (activePage) {
                activePage.animOpacity = 1;
                activePage.animSlideX = 0;
            }
            morphing = false;
        }
    }

    function step(rawDt) {
        const dt = Math.min(0.05, Math.max(0, rawDt));
        clock += dt;

        if (phase === "closing") {
            stepShove();
            return;
        }
        revealClock = clock;

        const n = Math.max(1, Math.ceil(dt / (1 / 240)));
        const h = dt / n;
        for (let i = 0; i < n; i++) {
            for (const key in sp) {
                const s = sp[key];
                s.v += (-s.k * (s.x - s.t) - s.c * s.v) * h;
                s.x += s.v * h;
            }
            if (phase === "bud" && sp.cy.x >= budReleaseTop)
                startGrow();
        }

        stepMorphContent(dt);

        const cw = Math.max(0, sp.cw.x);
        const ch = Math.max(0, sp.ch.x);
        const ctop = sp.cy.x;
        let cx;
        if (phase === "bud" || phase === "grow") {
            cx = clampedX(moduleX, cw);
            sp.cx.x = cx;
            sp.cx.t = cardX;
            sp.cx.v = 0;
        } else {
            cx = clampedX(sp.cx.x, cw);
        }

        if (rowsReady < 0 && phase !== "bud" && cw >= cardW * 0.9 && ch >= cardH * 0.85)
            rowsReady = clock;

        const m = Math.min(cw, ch);
        const span = Math.max(1, Math.min(160, Math.min(cardW, cardH) - 2 * cardRadius));
        const q = clamp01((m - 2 * cardRadius) / span);
        curRadius = m / 2 * (1 - q) + cardRadius * q;
        curPower = 2 + q;

        cardGeo = Qt.vector4d(cx, ctop + ch / 2, cw, ch);
        blend = blendMax * clamp01(1 - ctop / gap) * clamp01((ctop + ch) / gap);

        if ((phase === "grow" || phase === "morph") && rowsReady >= 0 && !morphing
                && Math.abs(sp.cw.x - sp.cw.t) < 1 && Math.abs(sp.ch.x - sp.ch.t) < 1
                && Math.abs(sp.cy.x - sp.cy.t) < 1 && Math.abs(sp.cx.x - sp.cx.t) < 1) {
            phase = "open";
        }
        const settled = Object.values(sp).every(s => Math.abs(s.x - s.t) < 0.05 && Math.abs(s.v) < 0.05);
        const revealDone = revealed || (rowsReady >= 0 && clock - rowsReady > 0.04 + revealFade + cardH * revealPerPx);
        if (revealDone && !morphing && settled) {
            revealed = true;
            idle = true;
        }
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.shown
        fragmentShader: Qt.resolvedUrl("shaders/card_mask.frag.qsb")

        property vector2d area: Qt.vector2d(width, height)
        property vector4d pill: Qt.vector4d(width / 2, -root.ph / 2, width + root.ph * 8, root.ph)
        property vector4d card: root.cardGeo
        property vector4d shape: Qt.vector4d(0, root.curRadius, root.curPower, 2)
        property vector4d tint: Qt.vector4d(Theme.colBg.r, Theme.colBg.g, Theme.colBg.b, 1)
        property real cardOn: root.shown && root.cardGeo.w > 1 ? 1 : 0
        property real blend: root.blend
    }

    Item {
        id: cardItem
        visible: root.shown
        x: root.cardGeo.x - root.cardGeo.z / 2
        y: root.cardGeo.y - root.cardGeo.w / 2
        width: root.cardGeo.z
        height: root.cardGeo.w
        clip: true
        focus: true
        Keys.onEscapePressed: root.close()

        Flickable {
            id: scroller
            anchors.fill: parent
            contentWidth: width
            contentHeight: root.activeContentH
            boundsBehavior: Flickable.StopAtBounds
            interactive: root.activeContentH > root.cardH

            function clampScroll() {
                const maxY = Math.max(0, contentHeight - height);
                if (contentY > maxY)
                    contentY = maxY;
            }

            onContentHeightChanged: clampScroll()
            onHeightChanged: clampScroll()

            Item {
                id: pageHost
                readonly property var revealHost: root
                x: (root.phase === "bud" || root.phase === "grow") ? (root.cardX - root.cardW / 2) - cardItem.x : 0
                width: root.cardW
                height: root.activeContentH
            }
        }
    }
}
