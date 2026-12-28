import QtQuick
import qs

HoverSurface {
    id: root

    property string label: ""
    property bool danger: false
    property bool primary: false
    property bool expandable: false
    property bool expanded: false

    width: Math.ceil(row.implicitWidth) + 20
    height: Theme.buttonHeight
    radius: Theme.radiusMd
    restFill: primary ? Theme.colHov : Theme.colSurface
    hoverFill: primary ? Theme.fillHover : Theme.colSurfaceHi

    Row {
        id: row
        x: (parent.width - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        UiText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: root.primary ? Theme.colBg : (root.danger ? Theme.colRed : Theme.colFg)
            font.bold: true
        }

        Icon {
            visible: root.expandable
            anchors.verticalCenter: parent.verticalCenter
            name: "chevron-down"
            flipped: root.expanded
            size: Theme.iconListSize
            strokeWidth: Theme.iconListStroke
            color: root.primary ? Theme.colBg : Theme.colSubtle
        }
    }
}
