import QtQuick
import qs

CardRow {
    id: root

    property string icon: ""
    property bool iconInteractive: false
    property bool iconOff: false
    property real iconLevel: 1
    property bool iconCharging: false
    property bool iconConnected: false
    property bool iconLow: false
    property string label: ""
    property string value: ""
    property bool valueMuted: false
    property string subtitle: ""
    property bool pickable: false
    property bool expanded: false
    property alias iconData: customIcon.data
    default property alias extraData: midCol.data

    signal iconClicked()
    signal labelClicked()

    height: Math.max(32, midCol.implicitHeight) + 12

    Rectangle {
        x: -4
        width: 32
        height: 32
        radius: 9
        anchors.verticalCenter: parent.verticalCenter
        color: root.iconInteractive && iconArea.containsMouse ? Theme.colSurface : "transparent"

        Item {
            id: customIcon
            anchors.fill: parent
        }

        Icon {
            visible: root.icon.length > 0
            anchors.centerIn: parent
            name: root.icon
            size: Theme.iconRowSize
            strokeWidth: Theme.iconRowStroke
            cutColor: root.iconInteractive && iconArea.containsMouse ? Theme.colSurface : Theme.colBg
            level: root.iconLevel
            off: root.iconOff
            charging: root.iconCharging
            connected: root.iconConnected
            low: root.iconLow
            color: root.iconOff ? Theme.colRed : (root.iconInteractive && iconArea.containsMouse ? Theme.colFg : Theme.colText2)
        }

        ClickArea {
            id: iconArea
            enabled: root.iconInteractive
            onClicked: root.iconClicked()
        }
    }

    Column {
        id: midCol
        x: Theme.cardIconCol
        width: parent.width - Theme.cardIconCol
        anchors.verticalCenter: parent.verticalCenter
        spacing: 7

        Item {
            id: topRow
            visible: root.label.length > 0 || root.value.length > 0
            width: parent.width
            height: Math.max(nameText.implicitHeight, valueText.implicitHeight)

            Row {
                id: nameRow
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                readonly property real maxW: Math.max(0, topRow.width - (valueText.visible ? valueText.implicitWidth + 10 : 0))

                UiText {
                    id: nameText
                    width: Math.min(implicitWidth, Math.max(0, nameRow.maxW - (root.pickable ? chevIcon.width + 6 : 0)))
                    text: root.label
                    elide: Text.ElideRight
                    color: root.pickable && nameArea.containsMouse ? Theme.colHov : Theme.colFg
                    font.pixelSize: Theme.titleSize
                    font.bold: true
                }

                Icon {
                    id: chevIcon
                    visible: root.pickable
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevron-down"
                    flipped: root.expanded
                    size: Theme.iconListSize
                    strokeWidth: Theme.iconListStroke
                    color: Theme.colSubtle
                }
            }

            ClickArea {
                id: nameArea
                anchors.fill: nameRow
                enabled: root.pickable
                onClicked: root.labelClicked()
            }

            UiText {
                id: valueText
                visible: root.value.length > 0
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: root.value
                color: root.valueMuted ? Theme.colMuted : Theme.colSubtle
                font.weight: Font.Medium
                tnum: true
            }
        }

        UiText {
            visible: root.subtitle.length > 0
            width: parent.width
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: root.subtitle
            elide: Text.ElideRight
            color: Theme.colSubtle
            font.weight: Font.Medium
        }
    }
}
