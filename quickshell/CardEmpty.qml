import QtQuick
import "./"

CardRow {
    id: root
    property string text: ""

    height: 30

    UiText {
        x: 42
        width: parent.width - 42
        height: parent.height
        topPadding: 2
        bottomPadding: 4
        verticalAlignment: Text.AlignVCenter
        text: root.text
        color: Theme.colMuted
        font.weight: Font.Medium
    }
}
