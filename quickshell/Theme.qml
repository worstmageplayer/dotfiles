pragma Singleton
import QtQuick

// Theme colors from palette/TEMPLATE.md (active flavour in palette/ACTIVE).
QtObject {
    property color colBg:  "#181825"
    property color colFg:  "#cdd6f4"
    property color colHov: "#b4befe"
    property color colSubtle: "#7f849c"
    property color colMuted: "#6c7086"
    property color colSurface: "#313244"
    property color colRed: "#f38ba8"
    property var colAccents: ["#cba6f7", "#89b4fa", "#89dceb", "#a6e3a1", "#fab387", "#f5c2e7"]

    property string fontFamily: "JetBrainsMonoNLNerdFontPropo"
    property int fontSize: 16
}
