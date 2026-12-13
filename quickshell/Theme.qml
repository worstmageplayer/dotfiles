pragma Singleton
import QtQuick

// Theme colors from palette/TEMPLATE.md (active flavour in palette/ACTIVE).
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
}
