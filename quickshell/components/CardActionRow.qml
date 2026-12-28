import QtQuick
import qs

CardRow {
    id: root

    property string icon: ""
    property string label: ""
    property string confirmLabel: ""
    property string value: ""
    property bool needsConfirm: false
    property bool confirming: false
    signal confirmStarted()
    signal triggered()

    x: -Theme.cardBleed
    width: parent ? parent.width + 2 * Theme.cardBleed : 0
    height: Theme.actionRowHeight

    function resetConfirm() {
        drainAnim.stop();
        confirming = false;
        drainBar.width = 0;
        drainBar.scale = 1;
        drainBar.opacity = 1;
    }

    HoverSurface {
        id: hover
        anchors.fill: parent
        showFill: !root.confirming
        onClicked: {
            if (!root.needsConfirm || root.confirming) {
                actionIcon.trigger();
                root.resetConfirm();
                root.triggered();
            } else {
                drainBar.width = root.width;
                drainBar.scale = 1;
                drainBar.opacity = 1;
                root.confirming = true;
                actionIcon.trigger();
                root.confirmStarted();
                drainAnim.restart();
            }
        }
    }

    Rectangle {
        id: drainBar
        visible: root.confirming
        x: 0
        y: 0
        height: root.height
        radius: Theme.radiusLg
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

    Item {
        x: 0
        width: Theme.cardTile
        height: root.height

        Icon {
            id: actionIcon
            visible: root.icon.length > 0
            anchors.centerIn: parent
            name: root.icon
            size: Theme.iconRowSize
            strokeWidth: Theme.iconRowStroke
            cutColor: root.confirming ? Theme.colRedBg : hover.backdrop
            color: root.confirming ? Theme.colRed : hover.ink
        }
    }

    Item {
        id: labelArea
        x: Theme.cardIconCol + Theme.cardBleed
        width: Math.max(0, parent.width - x - 8 - (valText.visible ? valText.implicitWidth + 10 : 0))
        height: parent.height
        readonly property real splitX: root.confirming ? Math.max(0, Math.min(width, drainBar.width - x)) : 0

        Item {
            x: labelArea.splitX
            width: Math.max(0, labelArea.width - labelArea.splitX)
            height: parent.height
            clip: true

            UiText {
                x: -labelArea.splitX
                width: labelArea.width
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: root.label
                elide: Text.ElideRight
                font.pixelSize: Theme.titleSize
                font.bold: true
            }
        }

        Item {
            visible: labelArea.splitX > 0
            x: 0
            width: labelArea.splitX
            height: parent.height
            clip: true

            UiText {
                x: 0
                width: labelArea.width
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: root.confirmLabel.length > 0 ? root.confirmLabel : (root.needsConfirm ? "Click again to " + root.label.toLowerCase() : root.label)
                elide: Text.ElideRight
                color: Theme.colRed
                font.pixelSize: Theme.titleSize
                font.bold: true
            }
        }
    }

    UiText {
        id: valText
        visible: root.value.length > 0 && !root.confirming
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        text: root.value
        color: Theme.colSubtle
        font.weight: Font.Medium
    }
}
