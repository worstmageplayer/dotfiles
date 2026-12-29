import QtQuick
import qs

Rectangle {
    id: seg

    property var labels: []
    property int activeIndex: -1
    signal picked(int idx)

    x: Theme.cardIconCol
    width: parent ? parent.width - Theme.cardIconCol : 0
    height: parent ? parent.height : Theme.buttonHeight + 6
    radius: Theme.radiusLg
    color: Theme.colCrust

    onLabelsChanged: segInner.hoveredIndex = -1
    onVisibleChanged: if (!visible) segInner.hoveredIndex = -1

    Item {
        id: segInner
        anchors.fill: parent
        anchors.margins: 3
        readonly property int count: Math.max(1, seg.labels.length)
        readonly property real btnW: Math.max(0, (width - (count - 1) * 4) / count)
        readonly property real btnRadius: Theme.radiusLg - anchors.margins
        property int pillIdx: 0
        property bool slidePill: false
        property bool wasActive: false
        property int hoveredIndex: -1

        Component.onCompleted: {
            if (seg.activeIndex >= 0) {
                pillIdx = seg.activeIndex;
                wasActive = true;
            }
        }

        Connections {
            target: seg
            function onActiveIndexChanged() {
                if (seg.activeIndex >= 0) {
                    segInner.slidePill = segInner.wasActive;
                    segInner.pillIdx = seg.activeIndex;
                }
                segInner.wasActive = seg.activeIndex >= 0;
            }
        }

        // Layer 1: hover fills + base labels (underneath the selected pill)
        Row {
            anchors.fill: parent
            spacing: 4

            Repeater {
                model: seg.labels

                Rectangle {
                    id: slot
                    required property string modelData
                    required property int index
                    readonly property bool hovered: segInner.hoveredIndex === index
                    readonly property bool selected: seg.activeIndex === index

                    width: segInner.btnW
                    height: Theme.buttonHeight
                    radius: segInner.btnRadius
                    color: slot.hovered && !slot.selected ? Theme.colSurface : "transparent"

                    UiText {
                        anchors.fill: parent
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: slot.modelData
                        color: slot.hovered ? Theme.colFg : Theme.colText2
                        font.bold: true
                        tnum: true

                        Behavior on color {
                            ColorAnimation {
                                duration: 140
                            }
                        }
                    }
                }
            }
        }

        // Layer 2: sliding selected pill with clipped dark knockout labels
        Rectangle {
            id: pill
            x: segInner.pillIdx * (segInner.btnW + 4)
            y: 0
            width: segInner.btnW
            height: Theme.buttonHeight
            radius: segInner.btnRadius
            color: Theme.colHov
            opacity: seg.activeIndex >= 0 ? 1 : 0
            clip: true

            Behavior on x {
                enabled: segInner.slidePill
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: 140
                }
            }

            Row {
                x: -pill.x
                width: segInner.width
                height: parent.height
                spacing: 4

                Repeater {
                    model: seg.labels

                    UiText {
                        required property string modelData

                        width: segInner.btnW
                        height: Theme.buttonHeight
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: modelData
                        color: Theme.colBg
                        font.bold: true
                        tnum: true
                    }
                }
            }
        }

        // Layer 3: transparent hit targets
        Row {
            anchors.fill: parent
            spacing: 4

            Repeater {
                model: seg.labels

                Item {
                    id: hitSlot
                    required property int index

                    width: segInner.btnW
                    height: Theme.buttonHeight

                    ClickArea {
                        id: hitArea
                        onContainsMouseChanged: {
                            if (hitArea.containsMouse)
                                segInner.hoveredIndex = hitSlot.index;
                            else if (segInner.hoveredIndex === hitSlot.index)
                                segInner.hoveredIndex = -1;
                        }
                        onClicked: seg.picked(hitSlot.index)
                    }
                }
            }
        }
    }
}
