import QtQuick
import qs
import qs.components
import qs.services

DropdownCard {
    id: root

    onCardOpened: DisplayService.refresh()

    Timer {
        interval: 2000
        repeat: true
        running: root.isOpen
        onTriggered: DisplayService.refresh()
    }

    CardSection {
        CardHeader {
            text: "Display"
        }

        CardIconRow {
            icon: "brightness"
            iconLevel: BrightnessService.percent / 100
            label: DisplayService.monitorName || "Screen"
            value: BrightnessService.percent + "%"

            CardBar {
                value: BrightnessService.percent / 100
                interactive: true
                onMoved: v => BrightnessService.setPercent(v * 100)
                onWheeled: steps => BrightnessService.step(steps)
            }
        }

        CardRow {
            visible: DisplayService.resolutionText.length > 0 || DisplayService.renderGpu.length > 0 || DisplayService.dgpuStatus.length > 0
            height: statsCol.implicitHeight

            Column {
                id: statsCol
                x: Theme.cardIconCol
                width: parent.width - Theme.cardIconCol
                topPadding: 4

                KvRow {
                    visible: DisplayService.resolutionText.length > 0
                    label: "Resolution"
                    value: DisplayService.resolutionText
                }

                KvRow {
                    visible: DisplayService.renderGpu.length > 0
                    label: "Render GPU"
                    value: DisplayService.renderGpu
                }

                KvRow {
                    visible: DisplayService.dgpuName.length > 0 && DisplayService.dgpuStatus.length > 0
                    label: DisplayService.dgpuName
                    value: DisplayService.dgpuStatus
                    valueColor: DisplayService.dgpuActive ? Theme.colHov : Theme.colMuted
                }
            }
        }
    }

    CardSection {
        visible: DisplayService.availableRates.length > 1
        showDivider: true

        CardHeader {
            text: "Refresh rate"
        }

        CardRow {
            height: Theme.buttonHeight + 6

            SegmentedBar {
                labels: DisplayService.availableRates.map(r => r + " Hz")
                activeIndex: DisplayService.availableRates.indexOf(DisplayService.refreshRate)
                onPicked: idx => DisplayService.setRefreshRate(DisplayService.availableRates[idx])
            }
        }
    }

    CardSection {
        visible: DisplayService.monitorName.length > 0
        showDivider: true

        CardHeader {
            text: "Scale"
        }

        CardRow {
            height: Theme.buttonHeight + 6

            SegmentedBar {
                labels: DisplayService.scalePresets.map(s => s + "×")
                activeIndex: DisplayService.scalePresets.findIndex(s => Math.abs(s - DisplayService.scale) < 0.02)
                onPicked: idx => DisplayService.setScale(DisplayService.scalePresets[idx])
            }
        }
    }

    component KvRow: Item {
        id: kv
        property string label: ""
        property string value: ""
        property color valueColor: Theme.colFg
        width: parent ? parent.width : 0
        height: Theme.controlHeight

        UiText {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: kv.label
            color: Theme.colSubtle
            font.weight: Font.Medium
        }

        UiText {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: kv.value
            color: kv.valueColor
            font.bold: true
            tnum: true
        }
    }
}
