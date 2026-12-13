import QtQuick
import QtQuick.Layouts
import "./"

Item {
    id: mod
    property bool clickable: false
    property bool active: false
    property bool dimmed: false
    default property alias contentData: innerRow.data
    signal clicked()
    signal wheeled(int delta)

    readonly property bool hovered: modArea.containsMouse
    readonly property color fgColor: {
        if (clickable && (hovered || active))
            return Theme.colHov;
        return dimmed ? Theme.colMuted : Theme.colFg;
    }

    implicitWidth: innerRow.implicitWidth + 16
    Layout.fillHeight: true

    Row {
        id: innerRow
        anchors.centerIn: parent
        height: parent.height
        spacing: 6
    }

    MouseArea {
        id: modArea
        anchors.fill: parent
        hoverEnabled: mod.clickable
        cursorShape: mod.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: {
            if (mod.clickable)
                mod.clicked();
        }
        onWheel: event => mod.wheeled(event.angleDelta.y)
    }
}
