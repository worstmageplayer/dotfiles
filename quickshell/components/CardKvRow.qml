import QtQuick
import qs

Item {
    id: root

    property string label: ""
    property string value: ""
    property color valueColor: Theme.colFg

    width: parent ? parent.width : 0
    height: Theme.controlHeight

    UiText {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        color: Theme.colSubtle
        font.weight: Font.Medium
    }

    UiText {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: root.value
        color: root.valueColor
        font.bold: true
        tnum: true
    }
}
