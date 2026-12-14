import QtQuick

Item {
    id: root

    property bool open: false
    property real contentHeight: 0

    width: parent ? parent.width : 0
    height: open ? contentHeight : 0
    clip: true
    visible: open || height > 0.5
    opacity: open ? 1 : 0

    Behavior on height {
        NumberAnimation {
            duration: 220
            easing.type: Easing.OutCubic
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }
}
