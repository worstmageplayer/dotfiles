import QtQuick
import qs

Item {
    id: root

    property color fgColor: Theme.colFg
    property color cutColor: Theme.colBg
    property real size: Theme.iconBarSize
    property real strokeWidth: Theme.iconBarStroke
    property bool connected: false
    property bool connecting: false
    property bool centerWhenDisconnected: false
    property string country: ""
    readonly property bool showCode: connected && country.length > 0

    implicitWidth: Math.round(size * 28.5 / 24)
    implicitHeight: size

    Icon {
        id: shieldIcon
        x: (!root.showCode && root.centerWhenDisconnected) ? (root.width - root.size) / 2 : 0
        y: 0
        name: "vpn"
        size: root.size
        strokeWidth: root.strokeWidth
        color: root.fgColor
        cutColor: root.cutColor
        connected: root.showCode
        off: !root.connected && !root.connecting

        SequentialAnimation on opacity {
            running: root.connecting && root.visible
            loops: Animation.Infinite
            alwaysRunToEnd: false
            NumberAnimation {
                to: 0.32
                duration: 520
                easing.type: Easing.InOutSine
            }
            NumberAnimation {
                to: 1.0
                duration: 520
                easing.type: Easing.InOutSine
            }
            onRunningChanged: {
                if (!running)
                    shieldIcon.opacity = 1.0;
            }
        }
    }

    UiText {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: -Math.round(root.size / 16)
        text: root.country
        color: root.fgColor
        opacity: root.showCode ? 1 : 0
        font {
            pixelSize: Math.round(root.size * 0.56)
            weight: Font.ExtraBold
            letterSpacing: -0.4
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 140
                easing.type: Easing.OutCubic
            }
        }
    }
}
