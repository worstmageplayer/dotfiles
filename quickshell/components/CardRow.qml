import QtQuick

Item {
    id: root

    readonly property var cardHost: {
        for (let p = parent; p; p = p.parent) {
            if (p.cardHost)
                return p.cardHost;
        }
        return null;
    }
    readonly property real reveal: cardHost ? cardHost.revealOf(root) : 1

    width: parent ? parent.width : 0
    opacity: reveal
    transform: Translate {
        y: (1 - root.reveal) * -8
    }
}
