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
    property color subtitleColor: Theme.colSubtle
    property bool twoLine: false
    property bool pickable: false
    property bool expanded: false
    property bool _ready: false
    readonly property color tileBackdrop: tile.backdrop
    readonly property color tileInk: tile.ink
    property alias iconData: customIcon.data
    default property alias extraData: midCol.data

    signal iconClicked()
    signal labelClicked()

    height: twoLine ? Theme.heroRowHeight : Math.max(Theme.cardTile, midCol.implicitHeight) + 12

    Component.onCompleted: _ready = true

    HoverSurface {
        id: tile
        x: -Theme.cardBleed
        width: Theme.cardTile
        height: Theme.cardTile
        radius: 9
        anchors.verticalCenter: parent.verticalCenter
        interactive: root.iconInteractive
        onClicked: root.iconClicked()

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
            cutColor: tile.backdrop
            level: root.iconLevel
            off: root.iconOff
            charging: root.iconCharging
            connected: root.iconConnected
            low: root.iconLow
            color: root.iconOff ? Theme.colRed : tile.ink
        }
    }

    Column {
        id: midCol
        x: Theme.cardIconCol
        width: parent.width - Theme.cardIconCol
        y: Math.round((parent.height - height) / 2)
        spacing: root.twoLine ? 5 : 7

        Behavior on y {
            enabled: root.twoLine && root._ready
            NumberAnimation {
                duration: 150
                easing.type: Easing.OutCubic
            }
        }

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
            id: subText
            visible: root.subtitle.length > 0
            width: parent.width
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: root.subtitle
            elide: Text.ElideRight
            color: root.subtitleColor
            font.weight: Font.Medium
            opacity: visible ? 1 : 0

            Behavior on opacity {
                enabled: root.twoLine && root._ready
                NumberAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}
