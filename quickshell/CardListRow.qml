import QtQuick
import "./"

Rectangle {
    id: root
    required property var card
    property int vi: 0
    property string label: ""
    property bool active: false
    property bool busy: false
    property string leadingGlyph: ""
    default property alias rightData: rightRow.data
    signal clicked()

    width: card.cardW - 32 - 38
    height: 30
    radius: 8
    color: area.containsMouse ? Theme.colSurface : "transparent"
    opacity: card.lineOpacity(vi)
    transform: Translate {
        y: card.lineShift(vi)
    }

    Item {
        x: 8
        width: 14
        height: 14
        anchors.verticalCenter: parent.verticalCenter

        Rectangle {
            visible: root.leadingGlyph.length === 0 && !root.busy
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
            visible: root.leadingGlyph.length === 0 && root.busy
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

        Text {
            visible: root.leadingGlyph.length > 0
            anchors.centerIn: parent
            text: root.leadingGlyph
            color: Theme.colSubtle
            font {
                family: Theme.fontFamily
                pixelSize: 12
            }
        }
    }

    Text {
        x: 32
        width: Math.max(0, parent.width - 32 - 8 - (rightRow.width > 0 ? rightRow.width + 10 : 0))
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        elide: Text.ElideRight
        color: root.active ? Theme.colFg : Theme.colText2
        font {
            family: Theme.fontFamily
            pixelSize: 12
            bold: true
        }
    }

    Row {
        id: rightRow
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
