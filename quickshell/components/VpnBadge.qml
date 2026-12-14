import QtQuick
import qs

Rectangle {
    id: root

    property color fgColor: Theme.colFg
    property bool compact: false

    color: "transparent"
    border.color: fgColor
    border.width: 1.5
    radius: 4
    implicitWidth: badgeText.implicitWidth + (compact ? 6 : 8)
    implicitHeight: badgeText.implicitHeight + 4

    UiText {
        id: badgeText
        anchors.centerIn: parent
        text: "VPN"
        color: root.fgColor
        font.pixelSize: root.compact ? 9 : 10
        font.weight: Font.ExtraBold
    }
}
