import QtQuick
import qs

Rectangle {
    id: root

    property string label: ""
    property bool danger: false
    property bool primary: false
    signal clicked()

    width: labelText.implicitWidth + 20
    height: 28
    radius: Theme.radiusMd
    color: {
        if (primary)
            return area.containsMouse ? Theme.fillHover : Theme.colHov;
        return area.containsMouse ? Theme.colSurfaceHi : Theme.colSurface;
    }

    UiText {
        id: labelText
        anchors.centerIn: parent
        text: root.label
        color: root.primary ? Theme.colBg : (root.danger ? Theme.colRed : Theme.colFg)
        font.bold: true
    }

    ClickArea {
        id: area
        onClicked: root.clicked()
    }
}
