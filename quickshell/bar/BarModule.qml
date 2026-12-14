import QtQuick
import QtQuick.Layouts
import qs

Item {
    id: mod

    property var card: null
    property bool clickable: card !== null
    property bool active: card !== null && card.isOpen
    property bool dimmed: false
    property int itemSpacing: Theme.barGap
    default property alias contentData: innerRow.data
    signal clicked()
    signal wheeled(int delta)

    readonly property bool hovered: modArea.containsMouse
    readonly property color fgColor: {
        if (clickable && (hovered || active))
            return Theme.colHov;
        return dimmed ? Theme.colMuted : Theme.colFg;
    }

    implicitWidth: innerRow.implicitWidth + Theme.barModulePad * 2
    Layout.fillHeight: true

    Row {
        id: innerRow
        anchors.centerIn: parent
        height: parent.height
        spacing: mod.itemSpacing
    }

    MouseArea {
        id: modArea
        anchors.fill: parent
        hoverEnabled: mod.clickable
        cursorShape: mod.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: {
            if (mod.card)
                mod.card.toggle();
            if (mod.clickable)
                mod.clicked();
        }
        onWheel: event => mod.wheeled(event.angleDelta.y)
    }
}
