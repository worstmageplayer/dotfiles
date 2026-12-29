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
        id: labelText
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, Math.max(0, parent.width - 80))
        text: root.label
        elide: Text.ElideRight
        color: Theme.colSubtle
        font.weight: Font.Medium
    }

    UiText {
        id: valueText
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, Math.max(0, parent.width - labelText.width - 12))
        horizontalAlignment: Text.AlignRight
        text: root.value
        elide: Text.ElideRight
        color: root.valueColor
        font.bold: true
        tnum: true
    }
}
