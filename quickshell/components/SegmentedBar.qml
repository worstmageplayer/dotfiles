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

    Item {
        id: segInner
        anchors.fill: parent
        anchors.margins: 3
        readonly property int count: Math.max(1, seg.labels.length)
        readonly property real btnW: (width - (count - 1) * 4) / count
        readonly property real btnRadius: Theme.radiusLg - anchors.margins

        Rectangle {
            x: Math.max(0, seg.activeIndex) * (segInner.btnW + 4)
            y: 0
            width: segInner.btnW
            height: Theme.buttonHeight
            radius: segInner.btnRadius
            color: Theme.colHov
            opacity: seg.activeIndex >= 0 ? 1 : 0

            Behavior on x {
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
        }

        Row {
            anchors.fill: parent
            spacing: 4

            Repeater {
                model: seg.labels

                HoverSurface {
                    id: segBtn
                    required property string modelData
                    required property int index
                    readonly property bool selected: seg.activeIndex === index

                    width: segInner.btnW
                    height: Theme.buttonHeight
                    radius: segInner.btnRadius
                    showFill: !selected
                    onClicked: seg.picked(segBtn.index)

                    UiText {
                        anchors.centerIn: parent
                        text: segBtn.modelData
                        color: segBtn.selected ? Theme.colBg : segBtn.ink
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
    }
}
