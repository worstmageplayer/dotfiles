import Quickshell
import Quickshell.Io

Scope {
    id: root

    readonly property real halfLifeDays: 14
    property var entries: ({})

    function decay(e) {
        if (!e || typeof e.c !== "number" || typeof e.t !== "number" || !isFinite(e.c) || !isFinite(e.t) || e.c < 0)
            return 0;
        const ageDays = Math.max(0, (Date.now() - e.t) / 86400000);
        return e.c * Math.pow(0.5, ageDays / halfLifeDays);
    }

    function boost(id) {
        const e = Object.prototype.hasOwnProperty.call(entries, id) ? entries[id] : null;
        return e ? 6 * Math.log2(1 + decay(e)) : 0;
    }

    function bump(id) {
        const e = Object.prototype.hasOwnProperty.call(entries, id) ? entries[id] : null;
        const next = { c: (e ? decay(e) : 0) + 1, t: Date.now() };
        const copy = Object.assign({}, entries);
        copy[id] = next;
        entries = copy;
        file.setText(JSON.stringify(entries));
    }

    FileView {
        id: file
        path: Quickshell.statePath("launcher-frecency.json")
        blockLoading: true
        atomicWrites: true
        printErrors: false

        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                root.entries = parsed && typeof parsed === "object" && !Array.isArray(parsed) ? parsed : {};
            } catch (e) {
                root.entries = {};
            }
        }
        onLoadFailed: root.entries = {}
    }
}
