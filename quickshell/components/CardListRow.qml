import QtQuick
import qs

CardRow {
    id: root

    property string label: ""
    property string status: ""
    property bool active: false
    property bool busy: false
    property string leadingIcon: ""
    readonly property bool hovered: hover.hovered
    readonly property color rowBg: hover.backdrop
    default property alias rightData: rightExtra.data
    signal clicked()

    height: Theme.rowHeight

    HoverSurface {
        id: hover
        anchors.fill: parent
        radius: Theme.radiusMd
        onClicked: root.clicked()
    }

    Item {
        x: 8
        width: Theme.iconListSize
        height: Theme.iconListSize
        anchors.verticalCenter: parent.verticalCenter

        Rectangle {
            visible: root.leadingIcon.length === 0 && !root.busy
            anchors.centerIn: parent
            width: 12
            height: 12
            radius: width / 2
            color: "transparent"
            border.width: 1.5
            border.color: root.active ? Theme.colHov : Theme.colMuted

            Rectangle {
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: width / 2
                visible: root.active
                color: Theme.colHov
            }
        }

        Loader {
            active: root.leadingIcon.length === 0 && root.busy
            anchors.centerIn: parent
            sourceComponent: Canvas {
                id: spinner
                width: 12
                height: 12
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    ctx.strokeStyle = Theme.colHov;
                    ctx.lineWidth = 1.5;
                    ctx.setLineDash([3, 2]);
                    ctx.beginPath();
                    ctx.arc(6, 6, 5, 0, Math.PI * 2);
                    ctx.stroke();
                }
                Connections {
                    target: Theme
                    function onColHovChanged() {
                        spinner.requestPaint();
                    }
                }
                RotationAnimator on rotation {
                    from: 0
                    to: 360
                    duration: 1200
                    loops: Animation.Infinite
                    running: spinner.visible
                }
            }
        }

        Loader {
            active: root.leadingIcon.length > 0
            anchors.centerIn: parent
            sourceComponent: Icon {
                name: root.leadingIcon
                size: Theme.iconListSize
                strokeWidth: Theme.iconListStroke
                cutColor: root.rowBg
                color: hover.hovered ? Theme.colFg : Theme.colSubtle
            }
        }
    }

    UiText {
        x: Theme.cardListTextX
        width: Math.max(0, parent.width - x - 8 - (rightRow.width > 0 ? rightRow.width + 10 : 0))
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        elide: Text.ElideRight
        color: root.active ? Theme.colFg : hover.ink
        font.bold: true
    }

    Row {
        id: rightRow
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        UiText {
            visible: root.status.length > 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.status
            color: root.active ? Theme.colSubtle : Theme.colMuted
            font.weight: Font.Medium
            tnum: true
        }

        Row {
            id: rightExtra
            visible: childrenRect.width > 0
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
        }
    }
}
