import QtQuick
import qs

Rectangle {
    id: root

    property bool interactive: true
    property bool showFill: true
    property color restFill: "transparent"
    property color hoverFill: Theme.colSurface
    property color restInk: Theme.colText2
    readonly property bool hovered: area.containsMouse
    readonly property color ink: hovered ? Theme.colFg : restInk
    readonly property color backdrop: color.a > 0 ? color : Theme.colBg
    signal clicked()

    radius: Theme.radiusLg
    color: hovered && showFill ? hoverFill : restFill

    ClickArea {
        id: area
        enabled: root.interactive
        onClicked: root.clicked()
    }
}
