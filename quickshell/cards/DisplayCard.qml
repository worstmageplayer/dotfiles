import QtQuick
import qs
import qs.components
import qs.services

CardPage {
    id: root

    readonly property int rateIndex: DisplayService.availableRates.indexOf(DisplayService.refreshRate)
    readonly property int scaleIndex: DisplayService.scalePresets.findIndex(s => Math.abs(s - DisplayService.scale) < 0.02)

    onCardOpened: DisplayService.refresh()

    Timer {
        interval: 2000
        repeat: true
        running: root.isOpen
        onTriggered: DisplayService.refresh()
    }

    CardSection {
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
            height: statsCol.implicitHeight

            Column {
                id: statsCol
                x: Theme.cardIconCol
                width: parent.width - Theme.cardIconCol
                topPadding: 4

                CardKvRow {
                    label: "Resolution"
                    value: DisplayService.resolutionText.length > 0 ? DisplayService.resolutionText : "—"
                    valueColor: DisplayService.resolutionText.length > 0 ? Theme.colFg : Theme.colMuted
                }

                CardKvRow {
                    label: "Render GPU"
                    value: DisplayService.renderGpu.length > 0 ? DisplayService.renderGpu : "—"
                    valueColor: DisplayService.renderGpu.length > 0 ? Theme.colFg : Theme.colMuted
                }

                CardKvRow {
                    visible: DisplayService.dgpuName.length > 0
                    label: DisplayService.dgpuName
                    value: DisplayService.dgpuStatus.length > 0 ? DisplayService.dgpuStatus : "—"
                    valueColor: DisplayService.dgpuActive ? Theme.colPeach : Theme.colMuted
                }
            }
        }
    }

    CardSection {
        visible: DisplayService.availableRates.length > 1
        showDivider: true

        CardSegmentedRow {
            icon: "refresh"
            iconLevel: DisplayService.availableRates.length > 1 && root.rateIndex >= 0
                ? root.rateIndex / (DisplayService.availableRates.length - 1)
                : 0
            labels: DisplayService.availableRates.map(r => r + " Hz")
            activeIndex: root.rateIndex
            onPicked: idx => DisplayService.setRefreshRate(DisplayService.availableRates[idx])
        }
    }

    CardSection {
        visible: DisplayService.monitorName.length > 0
        showDivider: true

        CardSegmentedRow {
            icon: "scale"
            iconLevel: DisplayService.scalePresets.length > 1 && root.scaleIndex >= 0
                ? root.scaleIndex / (DisplayService.scalePresets.length - 1)
                : 0
            labels: DisplayService.scalePresets.map(s => Number(s.toFixed(2)) + "×")
            activeIndex: root.scaleIndex
            onPicked: idx => DisplayService.setScale(DisplayService.scalePresets[idx])
        }
    }
}
