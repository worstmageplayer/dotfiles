import QtQuick
import "./"

CardRow {
    id: root
    property string text: ""
    default property alias actions: actionsRow.data

    height: 24

    UiText {
        x: 42
        width: Math.max(0, root.width - 42 - (actionsRow.width > 0 ? actionsRow.width + 10 : 0))
        height: 22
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
        height: 22
        spacing: 2
    }
}
