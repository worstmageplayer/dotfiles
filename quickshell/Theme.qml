pragma Singleton
import QtQuick

QtObject {
    property color colBg: "#181825"
    property color colCrust: "#11111b"
    property color colFg: "#cdd6f4"
    property color colText2: "#a6adc8"
    property color colHov: "#b4befe"
    property color fillHover: "#c4ccff"
    property color colSubtle: "#7f849c"
    property color colMuted: "#6c7086"
    property color colSurface: "#313244"
    property color colSurfaceHi: "#45475a"
    property color colRed: "#f38ba8"
    property color colRedBg: "#372837"
    property var colAccents: ["#cba6f7", "#89b4fa", "#89dceb", "#a6e3a1", "#fab387", "#f5c2e7"]

    property string fontFamily: "JetBrainsMonoNLNerdFontPropo"
    property int fontSize: 16
    property int textSize: 12
    property int titleSize: 13
    property int clockSize: 22
    property bool iconDimTrack: false

    readonly property int barHeight: 28
    readonly property int barModulePad: 11
    readonly property int barGap: 6
    readonly property int barCompactGap: 4

    readonly property int cardWidth: 360
    readonly property int cardPadX: 16
    readonly property int cardRadius: 28
    readonly property int cardGap: 12
    readonly property int cardIconCol: 42
    readonly property int cardListIndent: 38

    readonly property int radiusSm: 6
    readonly property int radiusMd: 8
    readonly property int radiusLg: 10

    readonly property int iconBarSize: 16
    readonly property real iconBarStroke: 2.0
    readonly property int iconRowSize: 18
    readonly property real iconRowStroke: 1.63
    readonly property int iconListSize: 14
    readonly property real iconListStroke: 1.20
}
