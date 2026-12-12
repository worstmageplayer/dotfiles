import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    readonly property real halfLifeDays: 14
    property var entries: ({})

    function decay(e) {
        const ageDays = Math.max(0, (Date.now() - e.t) / 86400000);
        return e.c * Math.pow(0.5, ageDays / halfLifeDays);
    }

    function boost(id) {
        const e = entries[id];
        return e ? 6 * Math.log2(1 + decay(e)) : 0;
    }

    function bump(id) {
        const e = entries[id];
        const next = { c: (e ? decay(e) : 0) + 1, t: Date.now() };
        const copy = Object.assign({}, entries);
        copy[id] = next;
        entries = copy;
        file.setText(JSON.stringify(entries));
    }

    FileView {
        id: file
        path: Quickshell.statePath("launcher-frecency.json")
        printErrors: false

        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                root.entries = parsed && typeof parsed === "object" ? parsed : {};
            } catch (e) {
                root.entries = {};
            }
        }
        onLoadFailed: root.entries = {}
    }
}
