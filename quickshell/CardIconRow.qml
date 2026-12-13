import QtQuick
import "./"

Item {
    id: root
    required property var card
    property int vi: 0
    property string icon: ""
    property int iconSize: 18
    property bool iconInteractive: false
    property bool iconOff: false
    property bool iconActive: false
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

    width: card.cardW - 32
    height: Math.max(32, midCol.implicitHeight) + 12
    opacity: card.lineOpacity(vi)
    transform: Translate {
        y: card.lineShift(vi)
    }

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

        Text {
            visible: root.icon.length > 0
            anchors.centerIn: parent
            text: root.icon
            color: {
                if (root.iconOff)
                    return Theme.colRed;
                if (root.iconActive)
                    return Theme.colHov;
                return root.iconInteractive && iconArea.containsMouse ? Theme.colFg : Theme.colText2;
            }
            font {
                family: Theme.fontFamily
                pixelSize: root.iconSize
            }
        }

        MouseArea {
            id: iconArea
            anchors.fill: parent
            enabled: root.iconInteractive
            hoverEnabled: root.iconInteractive
            cursorShape: root.iconInteractive ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.iconClicked()
        }
    }

    Column {
        id: midCol
        x: 42
        width: parent.width - 42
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

                Text {
                    id: nameText
                    width: Math.min(implicitWidth, Math.max(0, nameRow.maxW - (root.pickable ? chevText.implicitWidth + 6 : 0)))
                    text: root.label
                    elide: Text.ElideRight
                    color: root.pickable && nameArea.containsMouse ? Theme.colHov : Theme.colFg
                    font {
                        family: Theme.fontFamily
                        pixelSize: 13
                        bold: true
                    }
                }

                Text {
                    id: chevText
                    visible: root.pickable
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.expanded ? "\uf077" : "\uf078"
                    color: Theme.colSubtle
                    font {
                        family: Theme.fontFamily
                        pixelSize: 10
                    }
                }
            }

            MouseArea {
                id: nameArea
                anchors.fill: nameRow
                enabled: root.pickable
                hoverEnabled: root.pickable
                cursorShape: root.pickable ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: root.labelClicked()
            }

            Text {
                id: valueText
                visible: root.value.length > 0
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: root.value
                color: root.valueMuted ? Theme.colMuted : Theme.colSubtle
                font {
                    family: Theme.fontFamily
                    pixelSize: 12
                    weight: Font.Medium
                    features: ({ "tnum": 1 })
                }
            }
        }

        Text {
            visible: root.subtitle.length > 0
            width: parent.width
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: root.subtitle
            elide: Text.ElideRight
            color: Theme.colSubtle
            font {
                family: Theme.fontFamily
                pixelSize: 12
                weight: Font.Medium
            }
        }
    }
}
