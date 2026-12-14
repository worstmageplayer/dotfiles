import QtQuick
import qs

Column {
    id: root

    property bool showDivider: false
    default property alias contentData: body.data

    width: parent ? parent.width : Theme.cardWidth

    CardRow {
        visible: root.showDivider
        height: 1

        Rectangle {
            anchors.fill: parent
            color: Theme.colSurface
        }
    }

    Column {
        id: body
        x: Theme.cardPadX
        width: root.width - Theme.cardPadX * 2
        topPadding: 10
        bottomPadding: 12
    }
}
