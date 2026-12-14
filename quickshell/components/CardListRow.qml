import QtQuick
import qs

CardRow {
    id: root

    property string label: ""
    property string status: ""
    property bool active: false
    property bool busy: false
    property string leadingIcon: ""
    readonly property bool hovered: area.containsMouse
    readonly property color rowBg: hovered ? Theme.colSurface : Theme.colBg
    default property alias rightData: rightExtra.data
    signal clicked()

    height: 30

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusMd
        color: root.hovered ? Theme.colSurface : "transparent"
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
            radius: 6
            color: "transparent"
            border.width: 1.5
            border.color: root.active ? Theme.colHov : Theme.colMuted

            Rectangle {
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                visible: root.active
                color: Theme.colHov
            }
        }

        Canvas {
            id: spinner
            visible: root.leadingIcon.length === 0 && root.busy
            anchors.centerIn: parent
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
            RotationAnimator on rotation {
                from: 0
                to: 360
                duration: 1200
                loops: Animation.Infinite
                running: spinner.visible
            }
        }

        Icon {
            id: leadIcon
            visible: root.leadingIcon.length > 0
            anchors.centerIn: parent
            name: root.leadingIcon
            size: Theme.iconListSize
            strokeWidth: Theme.iconListStroke
            cutColor: root.rowBg
            color: Theme.colSubtle
        }
    }

    UiText {
        x: 32
        width: Math.max(0, parent.width - 32 - 8 - (rightRow.width > 0 ? rightRow.width + 10 : 0))
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        elide: Text.ElideRight
        color: root.active ? Theme.colFg : Theme.colText2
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
            visible: children.length > 0
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
        }
    }

    ClickArea {
        id: area
        onEntered: {
            if (root.leadingIcon === "external")
                leadIcon.trigger();
        }
        onClicked: root.clicked()
    }
}
