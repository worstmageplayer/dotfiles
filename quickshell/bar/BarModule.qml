import QtQuick
import QtQuick.Layouts
import qs
import qs.components

Item {
    id: mod

    property var card: null
    readonly property bool clickable: card !== null
    property bool active: card !== null && card.isOpen
    property bool dimmed: false
    property int itemSpacing: Theme.barGap
    default property alias contentData: innerRow.data
    signal stepped(int steps)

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

    WheelArea {
        id: modArea
        hoverEnabled: mod.clickable
        cursorShape: mod.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: {
            if (mod.card)
                mod.card.toggle();
        }
        onStepped: steps => mod.stepped(steps)
    }
}
