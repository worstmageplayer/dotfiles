import QtQuick
import qs

CardRow {
    id: root

    property string text: ""

    height: Theme.rowHeight

    UiText {
        x: Theme.cardIconCol
        width: parent.width - Theme.cardIconCol
        height: parent.height
        topPadding: 2
        bottomPadding: 4
        verticalAlignment: Text.AlignVCenter
        text: root.text
        color: Theme.colMuted
        font.weight: Font.Medium
    }
}
