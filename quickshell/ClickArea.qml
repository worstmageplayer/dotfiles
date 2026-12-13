import QtQuick

MouseArea {
    anchors.fill: parent
    hoverEnabled: enabled
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
}
