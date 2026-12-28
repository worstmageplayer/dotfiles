import QtQuick
import qs

CardRow {
    id: root

    property string icon: ""
    property real iconLevel: 1
    property var labels: []
    property int activeIndex: -1
    signal picked(int idx)

    height: Theme.buttonHeight + 6

    Item {
        visible: root.icon.length > 0
        x: -Theme.cardBleed
        width: Theme.cardTile
        height: Theme.cardTile
        anchors.verticalCenter: parent.verticalCenter

        Icon {
            anchors.centerIn: parent
            name: root.icon
            size: Theme.iconRowSize
            strokeWidth: Theme.iconRowStroke
            color: Theme.colText2
            level: root.iconLevel
        }
    }

    SegmentedBar {
        labels: root.labels
        activeIndex: root.activeIndex
        onPicked: idx => root.picked(idx)
    }
}
