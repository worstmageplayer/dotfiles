import QtQuick
import "./"

Column {
    id: root
    required property var card
    property bool showDivider: false
    default property alias contentData: body.data

    width: card.cardW

    Rectangle {
        visible: root.showDivider
        width: root.width
        height: 1
        color: Theme.colSurface
    }

    Column {
        id: body
        width: root.width
        leftPadding: 16
        rightPadding: 16
        topPadding: 10
        bottomPadding: 12
    }
}
