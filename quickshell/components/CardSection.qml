import QtQuick
import qs

Column {
    id: root

    property bool showDivider: false
    default property alias contentData: body.data

    width: parent ? parent.width : Theme.cardWidth

    Rectangle {
        visible: root.showDivider
        width: root.width
        height: 1
        color: Theme.colSurface
        opacity: root.parent && root.parent.cardHost ? root.parent.cardHost.lineOpacity(0) : 1
    }

    Column {
        id: body
        x: Theme.cardPadX
        width: root.width - Theme.cardPadX * 2
        topPadding: 10
        bottomPadding: 12
    }
}
