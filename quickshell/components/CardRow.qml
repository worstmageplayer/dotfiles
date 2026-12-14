import QtQuick

Item {
    id: root

    property int vi: 0
    property var cardHost: null

    function findCard() {
        let p = parent;
        while (p) {
            if (p.cardHost)
                return p.cardHost;
            p = p.parent;
        }
        return null;
    }

    function bindCard() {
        const host = findCard();
        if (host !== cardHost)
            cardHost = host;
        if (cardHost)
            cardHost.noteRevealIndex(vi);
    }

    Component.onCompleted: {
        bindCard();
        if (!cardHost)
            Qt.callLater(bindCard);
    }
    onParentChanged: bindCard()
    onViChanged: {
        if (cardHost)
            cardHost.noteRevealIndex(vi);
    }

    width: parent ? parent.width : 0
    opacity: cardHost ? cardHost.lineOpacity(vi) : 1
    transform: Translate {
        y: root.cardHost ? root.cardHost.lineShift(root.vi) : 0
    }
}
