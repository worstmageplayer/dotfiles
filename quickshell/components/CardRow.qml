import QtQuick
import qs

Item {
    id: root

    readonly property var revealHosts: {
        const hosts = [];
        for (let p = parent; p; p = p.parent) {
            if (p.revealHost)
                hosts.push(p.revealHost);
        }
        return hosts;
    }
    readonly property real reveal: {
        if (!visible)
            return 1;
        let r = 1;
        for (let i = 0; i < revealHosts.length; i++)
            r *= revealHosts[i].revealOf(root);
        return r;
    }

    width: parent ? parent.width : 0
    opacity: reveal
    transform: Translate {
        y: (1 - root.reveal) * Theme.revealOffsetY
    }
}
