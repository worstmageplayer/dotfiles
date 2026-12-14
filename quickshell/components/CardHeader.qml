import QtQuick
import qs

CardRow {
    id: root

    property string text: ""
    default property alias actions: actionsRow.data

    height: Theme.controlHeight + 2

    UiText {
        x: Theme.cardIconCol
        width: Math.max(0, root.width - Theme.cardIconCol - (actionsRow.width > 0 ? actionsRow.width + 10 : 0))
        height: Theme.controlHeight
        verticalAlignment: Text.AlignVCenter
        text: root.text
        elide: Text.ElideRight
        color: Theme.colSubtle
        font.bold: true
    }

    Row {
        id: actionsRow
        anchors.right: parent.right
        anchors.rightMargin: -6
        height: Theme.controlHeight
        spacing: 2
    }
}
