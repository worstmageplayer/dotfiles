import QtQuick
import QtQuick.Layouts
import qs
import qs.components

Item {
    id: mod

    property var cardHost: null
    property var page: null
    readonly property bool clickable: cardHost !== null && page !== null
    property bool active: cardHost !== null && page !== null && cardHost.isOpen && cardHost.activePage === page
    property bool dimmed: false
    property int itemSpacing: Theme.barGap
    default property alias contentData: innerRow.data
    signal stepped(int steps)

    readonly property bool hovered: modArea.containsMouse
    readonly property color fgColor: {
        if (clickable && (hovered || active))
            return Theme.colHov;
        return dimmed ? Theme.colMuted : Theme.colFg;
    }

    implicitWidth: innerRow.implicitWidth + Theme.barModulePad * 2
    Layout.fillHeight: true

    Timer {
        id: scrubTimer
        interval: 80
        repeat: false
        onTriggered: {
            if (modArea.containsMouse && mod.cardHost && mod.page && mod.cardHost.isOpen && mod.cardHost.activePage !== mod.page)
                mod.cardHost.open(mod.page);
        }
    }

    Row {
        id: innerRow
        anchors.centerIn: parent
        height: parent.height
        spacing: mod.itemSpacing
    }

    WheelArea {
        id: modArea
        hoverEnabled: mod.clickable
        cursorShape: mod.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onContainsMouseChanged: {
            if (modArea.containsMouse) {
                if (mod.cardHost && mod.page && mod.cardHost.isOpen && mod.cardHost.activePage !== mod.page)
                    scrubTimer.restart();
            } else {
                scrubTimer.stop();
            }
        }
        onClicked: {
            scrubTimer.stop();
            if (mod.cardHost && mod.page)
                mod.cardHost.toggle(mod.page);
        }
        onStepped: steps => mod.stepped(steps)
    }
}
