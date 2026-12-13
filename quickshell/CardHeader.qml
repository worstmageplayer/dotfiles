import QtQuick
import "./"

Item {
    id: root
    required property var card
    property string text: ""
    property int vi: 0
    default property alias actions: actionsRow.data

    width: card.cardW - 32
    height: 24
    opacity: card.lineOpacity(vi)
    transform: Translate {
        y: card.lineShift(vi)
    }

    Text {
        x: 42
        width: Math.max(0, root.width - 42 - (actionsRow.width > 0 ? actionsRow.width + 10 : 0))
        height: 22
        verticalAlignment: Text.AlignVCenter
        text: root.text
        elide: Text.ElideRight
        color: Theme.colSubtle
        font {
            family: Theme.fontFamily
            pixelSize: 12
            bold: true
        }
    }

    Row {
        id: actionsRow
        anchors.right: parent.right
        anchors.rightMargin: -6
        height: 22
        spacing: 2
    }
}
