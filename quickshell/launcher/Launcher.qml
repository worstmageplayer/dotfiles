import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs
import "fuzzy.js" as Fuzzy
import "calc.js" as Calc

Scope {
    id: root

    readonly property real pw: 830
    readonly property real ph: 60
    readonly property real gap: 12
    readonly property real rowH: 46
    readonly property real pad: 8
    readonly property int maxRows: 7
    readonly property real cardRadius: 28
    readonly property real cardPower: 3
    readonly property real pillPower: 2.2
    readonly property real jiggle: 1
    readonly property real layerWidth: 1000
    readonly property real bodyLevel: 0.08
    readonly property real selLevel: 0.16
    readonly property real gravity: 1700

    property bool isOpen: false
    property bool shown: false
    property bool idle: true
    property ShellScreen _pickedScreen: null
    readonly property ShellScreen targetScreen: (_pickedScreen && Quickshell.screens.indexOf(_pickedScreen) >= 0) ? _pickedScreen : (Quickshell.screens.length ? Quickshell.screens[0] : null)
    readonly property real layerHeight: targetScreen ? targetScreen.height : 1080

    property var results: []
    property int sel: 0
    property int scrollTop: 0

    property real clock: 0
    property real rowsAt: 0
    property bool cardOn: false
    property bool cardVis: false
    property bool drip: false
    property bool closingDripPending: false
    property bool wasConn: false
    property bool wasVis: false
    property var timers: []
    property var fallers: []
    property var lastCard: ({ w: 0, h: 0, top: 0 })
    property var sp: makeSprings()

    property vector4d pillGeo: Qt.vector4d(0, 0, 0, 0)
    property vector4d cardGeo: Qt.vector4d(0, 0, 0, 0)
    property vector4d selGeo: Qt.vector4d(0, 0, 0, 0)
    property real pillPow: 2
    property real pillOn: 0
    property real cardMask: 0
    property real blend: 0
    property real selOn: 0
    property real contentOpacity: 0
    property real scroll: 0
    property real reveal: 0
    property real grow: 0

    property var fallerRows: []
    property var fallerGeo: []
    property var fallBoxes: [Qt.vector4d(0, 0, 0, 0), Qt.vector4d(0, 0, 0, 0), Qt.vector4d(0, 0, 0, 0), Qt.vector4d(0, 0, 0, 0), Qt.vector4d(0, 0, 0, 0), Qt.vector4d(0, 0, 0, 0), Qt.vector4d(0, 0, 0, 0), Qt.vector4d(0, 0, 0, 0)]
    property vector4d fallRot0: Qt.vector4d(0, 0, 0, 0)
    property vector4d fallRot1: Qt.vector4d(0, 0, 0, 0)
    property vector4d fallFade0: Qt.vector4d(1, 1, 1, 1)
    property vector4d fallFade1: Qt.vector4d(1, 1, 1, 1)
    property int fallCount: 0

    signal opened

    readonly property var apps: {
        const seen = {};
        const out = [];
        for (const e of DesktopEntries.applications.values) {
            if (!e || e.noDisplay || seen[e.id])
                continue;
            seen[e.id] = true;
            out.push({ entry: e, id: e.id, name: e.name });
        }
        return out;
    }

    Frecency {
        id: frecency
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            if (root.isOpen)
                root.close();
            else
                root.open();
        }
        function open(): void {
            root.open();
        }
        function close(): void {
            root.close();
        }
    }

    FrameAnimation {
        running: root.shown && !root.idle
        onTriggered: root.step(frameTime)
    }

    LauncherGlass {
        launcher: root
    }

    LauncherUi {
        launcher: root
    }

    function spring(x, k, c) {
        return { x: x, v: 0, t: x, k: k, c: c };
    }

    function makeSprings() {
        return {
            pw: spring(0, 170, 17),
            ph: spring(0, 260, 23),
            al: spring(0, 500, 45),
            ct: spring(0, 260, 30),
            cw: spring(0, 170, 17),
            ch: spring(0, 110, 16),
            cy: spring(-6, 110, 15),
            st: spring(pad, 600, 44),
            sb: spring(pad + rowH, 600, 44),
            scr: spring(0, 420, 40),
            pj: spring(0, 200, 24),
            po: spring(0, 90, 13.5),
            cj: spring(0, 160, 22)
        };
    }

    function clamp01(v) {
        return Math.max(0, Math.min(1, v));
    }

    function cardH(n) {
        return Math.min(n, maxRows) * rowH + pad * 2;
    }

    function after(ms, fn) {
        timers.push({ at: clock + ms / 1000, fn: fn });
    }

    function search(q) {
        if (!q.trim().length)
            return [];
        const out = [];
        const calcVal = Calc.evaluate(q);
        if (calcVal !== null) {
            const label = "= " + calcVal;
            const hlPos = [];
            for (let i = 2; i < label.length; i++)
                hlPos.push(i);
            out.push({ kind: "calc", value: calcVal, name: label, pos: hlPos });
        }
        if (!q.trim().startsWith("=")) {
            const matches = Fuzzy.search(apps, q, id => frecency.boost(id));
            for (let i = 0; i < matches.length; i++)
                out.push(matches[i]);
        }
        return out;
    }

    function showCard() {
        if (!cardVis) {
            sp.cw.x = pw * 0.86;
            sp.ch.x = ph * 0.7;
            sp.cy.x = -ph * 0.3;
            sp.st.x = pad;
            sp.sb.x = pad + rowH;
            sp.cy.v = 0;
            sp.ch.v = 0;
            sp.cw.v = 0;
            rowsAt = clock;
        }
        cardOn = true;
        cardVis = true;
        sp.cw.t = pw;
        sp.ch.t = cardH(results.length);
        sp.cy.t = ph / 2 + gap;
    }

    function hideCard() {
        if (!cardOn)
            return;
        cardOn = false;
        sp.cw.t = pw * 0.86;
        sp.ch.t = ph * 0.7;
        sp.cy.t = -ph * 0.3;
    }

    function setSel(n) {
        const prev = sel;
        sel = Math.max(0, Math.min(results.length - 1, n));
        const down = sel >= prev;
        const fast = [700, 46];
        const slow = [230, Math.max(19, 26 - 4 * jiggle)];
        const b = down ? fast : slow;
        const t = down ? slow : fast;
        sp.sb.k = b[0];
        sp.sb.c = b[1];
        sp.st.k = t[0];
        sp.st.c = t[1];
        let top = scrollTop;
        if (sel < top)
            top = sel;
        if (sel > top + maxRows - 1)
            top = sel - maxRows + 1;
        scrollTop = top;
        sp.scr.t = top;
        sp.st.t = pad + sel * rowH;
        sp.sb.t = pad + (sel + 1) * rowH;
        idle = false;
    }

    function move(delta) {
        if (results.length)
            setSel(sel + delta);
    }

    function fall() {
        const rows = [];
        const first = scrollTop;
        const last = Math.min(results.length, scrollTop + maxRows + 1);
        for (let i = first; i < last; i++)
            rows.push({ html: Fuzzy.highlight(results[i].name, results[i].pos, Theme.colHov), selected: i === sel });
        fallers.push({
            y: lastCard.top,
            y0: lastCard.top,
            fade: 1,
            w: lastCard.w,
            h: lastCard.h,
            vy: Math.max(sp.cy.v, 40),
            rot: 0,
            rv: (Math.random() < 0.5 ? -1 : 1) * (0.35 + Math.random() * 0.35),
            rows: rows,
            listY: pad - (sp.scr.x - first) * rowH
        });
        while (fallers.length > 8)
            fallers.shift();
        fallerRows = fallers.map(f => f.rows);
        cardOn = false;
        cardVis = false;
        wasVis = false;
        wasConn = false;
        sp.po.v += 20 * jiggle;
    }

    function setQuery(q) {
        const prevCalc = results.length > 0 && results[0].kind === "calc";
        const isMathQuery = prevCalc || q.trim().startsWith("=");
        const r = search(q);
        if (isOpen && !r.length && q.trim().length && cardOn && cardVis && !isMathQuery)
            fall();
        results = r;
        sel = 0;
        scrollTop = 0;
        sp.scr.t = 0;
        sp.scr.x = 0;
        if (!isOpen)
            return;
        idle = false;
        if (results.length) {
            showCard();
            sp.ch.t = cardH(results.length);
            setSel(0);
        } else {
            hideCard();
        }
    }

    function open() {
        if (isOpen)
            return;
        const mon = Hyprland.focusedMonitor;
        const match = mon ? Quickshell.screens.find(s => s.name === mon.name) : null;
        _pickedScreen = match || (Quickshell.screens.length ? Quickshell.screens[0] : null);
        timers = [];
        isOpen = true;
        results = [];
        sel = 0;
        scrollTop = 0;
        cardOn = false;
        cardVis = false;
        wasConn = false;
        wasVis = false;
        closingDripPending = false;
        for (const k in sp)
            sp[k].v = 0;
        sp.pw.x = 0;
        sp.ph.x = 0;
        sp.pw.t = ph;
        sp.ph.t = ph;
        sp.al.x = 0;
        sp.al.t = 1;
        sp.ct.t = 0;
        sp.ct.x = 0;
        sp.pj.x = 0;
        sp.pj.t = 0;
        sp.po.x = 0;
        sp.po.t = 0;
        sp.cj.x = 0;
        sp.cj.t = 0;
        sp.scr.x = 0;
        sp.scr.t = 0;
        drip = true;
        after(320, () => {
            if (isOpen) {
                sp.ct.t = 1;
                idle = false;
            }
        });
        idle = false;
        step(0);
        shown = true;
        opened();
    }

    function close() {
        if (!isOpen)
            return;
        timers = [];
        isOpen = false;
        sp.ct.t = 0;
        hideCard();
        const d = cardVis ? 190 : 40;
        after(d, () => {
            if (!isOpen) {
                sp.pw.t = ph;
                closingDripPending = true;
                idle = false;
            }
        });
        idle = false;
    }

    function launch() {
        const r = results[sel];
        if (!r)
            return;
        if (r.kind === "calc") {
            Quickshell.execDetached(["wl-copy", "--", r.value]);
            close();
            return;
        }
        frecency.bump(r.id);
        r.entry.execute();
        close();
    }

    function step(rawDt) {
        const dt = Math.min(0.05, Math.max(0, rawDt));
        clock += dt;

        const due = timers.filter(t => clock >= t.at);
        timers = timers.filter(t => clock < t.at);
        for (const t of due)
            t.fn();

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

        const H = layerHeight;
        const before = fallers.length;
        for (const f of fallers) {
            f.vy += gravity * dt;
            f.y += f.vy * dt;
            f.rot += f.rv * dt;
            const t = clamp01((f.y - f.y0) / Math.max(1, H - f.y0));
            const s = clamp01((t - 0.3) / 0.45);
            f.fade = 1 - s * s * (3 - 2 * s);
        }
        fallers = fallers.filter(f => f.y <= H + 40 && f.fade > 0.001);
        if (fallers.length !== before)
            fallerRows = fallers.map(f => f.rows);

        if (!cardOn && cardVis && sp.cy.x < -ph * 0.3 + 2 && sp.ch.x < ph * 0.7 + 3)
            cardVis = false;

        const u = clamp01((sp.cy.x + ph * 0.3) / (ph * 0.8 + gap));
        const g = sp.cy.x - ph / 2;
        const bl = 36 * clamp01(1 - g / gap);

        if (!isOpen && !drip && closingDripPending && sp.pw.x <= sp.ph.x + 2) {
            closingDripPending = false;
            drip = true;
            sp.ph.t = 0;
            sp.al.t = 0;
        }

        if (drip) {
            sp.pw.x = sp.ph.x;
            sp.pw.v = sp.ph.v;
            if (isOpen && sp.ph.x > ph * 0.96) {
                drip = false;
                sp.pw.t = pw;
                sp.pj.v -= 35 * jiggle;
            }
        }

        const J = jiggle;
        const conn = cardVis && bl > 2 * Math.max(g, 0) + 0.5;
        const mom = Math.min(1.6, 0.45 + Math.abs(sp.cy.v) / 380);
        if (wasConn && !conn && cardVis) {
            sp.pj.v -= 30 * mom * J;
            sp.po.v -= 60 * mom * J;
            sp.cj.v += 40 * mom * J;
        }
        if (!wasConn && conn && !cardOn) {
            sp.pj.v += 25 * mom * J;
            sp.po.v -= 45 * mom * J;
            sp.cj.v -= 30 * mom * J;
        }
        if (wasVis && !cardVis) {
            sp.pj.v += Math.min(50, Math.abs(sp.cy.v) * 0.12 + 15) * J;
            sp.po.v -= Math.min(90, Math.abs(sp.cy.v) * 0.2 + 25) * J;
        }
        wasConn = conn;
        wasVis = cardVis;
        {
            const f = conn ? clamp01((g + ph * 0.5) / (ph * 0.5 + gap)) : 0;
            sp.pj.t = f * 2 * J;
            sp.po.t = f * 6 * J;
        }
        if (!cardVis) {
            sp.cj.x = 0;
            sp.cj.v = 0;
        }

        const cx = layerWidth / 2;
        const pcy = Math.min(H / 2, H - ph / 2 - gap - cardH(maxRows) - 24);
        const pw0 = Math.max(0, sp.pw.x);
        const ph0 = Math.max(0, sp.ph.x);
        const pj = ph0 > ph * 0.5 ? sp.pj.x : 0;
        const pH = Math.max(0, ph0 + pj);
        const pW = Math.max(0, pw0 - pj * (drip ? 1 : 2.2));
        const pcyE = pcy + pj / 2 + (ph0 > ph * 0.5 ? sp.po.x : 0);

        const cw = Math.max(0, sp.cw.x - sp.cj.x * 1.6);
        const ch = Math.max(0, sp.ch.x + sp.cj.x);
        const ctop = pcy + sp.cy.x;
        lastCard = { w: cw, h: ch, top: ctop };

        const st = Math.min(sp.st.x, sp.sb.x);
        const sb = Math.max(sp.st.x, sp.sb.x);
        const stretch = Math.max(0, (sb - st) / rowH - 1);
        const selTop = ctop + st - sp.scr.x * rowH + 3;
        const selH = Math.max(0, sb - st - 6);
        const selW = Math.max(0, cw - pad * 2 - stretch * 10);

        pillGeo = Qt.vector4d(cx, pcyE, pW, pH);
        cardGeo = Qt.vector4d(cx, ctop + ch / 2, cw, ch);
        selGeo = Qt.vector4d(cx, selTop + selH / 2, selW, selH);
        pillOn = sp.al.x > 0.001 && pW > 0.5 ? 1 : 0;
        pillPow = 2 + (pillPower - 2) * clamp01((pw0 - ph0) / (pw - ph));
        cardMask = cardVis && ch > 1 ? 1 : 0;
        blend = Math.max(0, bl);
        selOn = cardVis && results.length ? clamp01((u - 0.7) / 0.3) : 0;
        contentOpacity = clamp01(sp.ct.x) * clamp01((pW - 260) / 300);
        scroll = sp.scr.x;
        reveal = u;
        grow = clamp01((ch - 20) / ((cardH(results.length) - 20) || 1));

        if (fallers.length > 0 || fallCount > 0) {
            const boxes = [];
            const rots = [0, 0, 0, 0, 0, 0, 0, 0];
            const fades = [1, 1, 1, 1, 1, 1, 1, 1];
            const geo = [];
            for (let i = 0; i < 8; i++) {
                const f = fallers[i];
                if (f) {
                    boxes.push(Qt.vector4d(cx, f.y + f.h / 2, f.w, f.h));
                    rots[i] = f.rot;
                    fades[i] = f.fade;
                    geo.push({ x: cx - f.w / 2, y: f.y, w: f.w, h: f.h, rot: f.rot, listY: f.listY, fade: f.fade });
                } else {
                    boxes.push(Qt.vector4d(0, 0, 0, 0));
                }
            }
            fallBoxes = boxes;
            fallRot0 = Qt.vector4d(rots[0], rots[1], rots[2], rots[3]);
            fallRot1 = Qt.vector4d(rots[4], rots[5], rots[6], rots[7]);
            fallFade0 = Qt.vector4d(fades[0], fades[1], fades[2], fades[3]);
            fallFade1 = Qt.vector4d(fades[4], fades[5], fades[6], fades[7]);
            fallCount = Math.min(8, fallers.length);
            fallerGeo = geo;
        }

        if (!isOpen && sp.al.x < 0.01 && sp.ph.x < 0.5 && !fallers.length && !timers.length) {
            closingDripPending = false;
            shown = false;
            idle = true;
            return;
        }

        if (isOpen && !timers.length && !fallers.length && !drip && !closingDripPending) {
            const staggerDone = !cardOn || (clock - rowsAt > 0.26 + maxRows * 0.024 + 0.22);
            if (staggerDone) {
                let settled = true;
                for (const key in sp) {
                    const s = sp[key];
                    if (Math.abs(s.x - s.t) > 0.05 || Math.abs(s.v) > 0.05) {
                        settled = false;
                        break;
                    }
                }
                if (settled)
                    idle = true;
            }
        }
    }
}
