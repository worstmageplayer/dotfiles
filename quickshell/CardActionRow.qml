import QtQuick
import "./"

Rectangle {
    id: root
    required property var card
    property int vi: 0
    property string icon: ""
    property string label: ""
    property string confirmLabel: ""
    property string value: ""
    property bool needsConfirm: false
    property bool confirming: false
    signal confirmStarted()
    signal triggered()

    width: card.cardW - 32 + 8
    x: -4
    height: 40
    radius: 10
    color: !confirming && area.containsMouse ? Theme.colSurface : "transparent"
    opacity: card.lineOpacity(vi)
    transform: Translate {
        y: card.lineShift(vi)
    }

    function resetConfirm() {
        drainAnim.stop();
        confirming = false;
        drainBar.width = 0;
        drainBar.scale = 1;
        drainBar.opacity = 1;
    }

    Rectangle {
        id: drainBar
        visible: root.confirming
        x: 0
        y: 0
        height: root.height
        radius: root.radius
        color: Theme.colRedBg
        transformOrigin: Item.Center
        width: 0
        scale: 1
        opacity: 1

        SequentialAnimation {
            id: drainAnim

            NumberAnimation {
                target: drainBar
                property: "width"
                from: root.width
                to: root.height
                duration: 2800
                easing.type: Easing.Linear
            }

            ParallelAnimation {
                NumberAnimation {
                    target: drainBar
                    property: "scale"
                    from: 1
                    to: 0
                    duration: 200
                    easing.type: Easing.InQuad
                }

                NumberAnimation {
                    target: drainBar
                    property: "opacity"
                    from: 1
                    to: 0
                    duration: 200
                    easing.type: Easing.InQuad
                }
            }

            onFinished: root.resetConfirm()
        }
    }

    Text {
        x: 0
        width: root.height
        height: root.height
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.icon
        color: root.confirming ? Theme.colRed : (area.containsMouse ? Theme.colFg : Theme.colText2)
        font {
            family: Theme.fontFamily
            pixelSize: 18
        }
    }

    Item {
        id: labelArea
        x: 46
        width: Math.max(0, parent.width - 46 - 8 - (valText.visible ? valText.implicitWidth + 10 : 0))
        height: parent.height
        readonly property real splitX: root.confirming ? Math.max(0, Math.min(width, drainBar.width - x)) : 0

        Item {
            x: labelArea.splitX
            width: Math.max(0, labelArea.width - labelArea.splitX)
            height: parent.height
            clip: true

            Text {
                x: -labelArea.splitX
                width: labelArea.width
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: root.label
                elide: Text.ElideRight
                color: Theme.colFg
                font {
                    family: Theme.fontFamily
                    pixelSize: 13
                    bold: true
                }
            }
        }

        Item {
            visible: labelArea.splitX > 0
            x: 0
            width: labelArea.splitX
            height: parent.height
            clip: true

            Text {
                x: 0
                width: labelArea.width
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: root.confirmLabel.length > 0 ? root.confirmLabel : root.label
                elide: Text.ElideRight
                color: Theme.colRed
                font {
                    family: Theme.fontFamily
                    pixelSize: 13
                    bold: true
                }
            }
        }
    }

    Text {
        id: valText
        visible: root.value.length > 0 && !root.confirming
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        text: root.value
        color: Theme.colSubtle
        font {
            family: Theme.fontFamily
            pixelSize: 12
            weight: Font.Medium
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (!root.needsConfirm || root.confirming) {
                root.resetConfirm();
                root.triggered();
            } else {
                drainBar.width = root.width;
                drainBar.scale = 1;
                drainBar.opacity = 1;
                root.confirming = true;
                root.confirmStarted();
                drainAnim.restart();
            }
        }
    }
}
