import QtQuick
import qs

HoverSurface {
    id: root

    property string label: ""
    property bool danger: false
    property bool primary: false

    width: labelText.implicitWidth + 20
    height: Theme.buttonHeight
    radius: Theme.radiusMd
    restFill: primary ? Theme.colHov : Theme.colSurface
    hoverFill: primary ? Theme.fillHover : Theme.colSurfaceHi

    UiText {
        id: labelText
        anchors.centerIn: parent
        text: root.label
        color: root.primary ? Theme.colBg : (root.danger ? Theme.colRed : Theme.colFg)
        font.bold: true
    }
}
