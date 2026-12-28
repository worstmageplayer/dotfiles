import QtQuick
import qs

Item {
    id: root

    property var host: null
    property Item anchorItem: null
    property string group: "right"
    property real cardW: Theme.cardWidth
    default property alias contentData: body.data

    readonly property bool isOpen: host !== null && host.isOpen && host.activePage === root
    readonly property bool shown: host !== null && host.shown && (host.activePage === root || host.exitingPage === root)
    readonly property real pageHeight: body.implicitHeight

    property real animOpacity: 1
    property real animSlideX: 0

    signal cardOpened()
    signal cardClosed()

    function close() {
        if (host)
            host.close();
    }

    function focusCard() {
        if (host)
            host.focusCard();
    }

    width: cardW
    height: body.implicitHeight
    visible: shown
    opacity: animOpacity
    enabled: isOpen
    transform: Translate {
        x: root.animSlideX
    }

    Column {
        id: body
        width: parent.width
        topPadding: 6
        bottomPadding: 6
    }
}
