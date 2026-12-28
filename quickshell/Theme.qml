pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var colors: ({})
    property string paletteDir: ""
    property string flavour: ""

    function pick(token, fallback) {
        return colors[token] || fallback;
    }

    readonly property color colBase: pick("base", "#1e1e2e")
    readonly property color colBg: pick("mantle", "#181825")
    readonly property color colCrust: pick("crust", "#11111b")
    readonly property color colFg: pick("text", "#cdd6f4")
    readonly property color colText2: pick("subtext0", "#a6adc8")
    readonly property color colHov: pick("lavender", "#b4befe")
    readonly property color fillHover: Qt.tint(colHov, Qt.rgba(1, 1, 1, 0.215))
    readonly property color colSubtle: pick("overlay1", "#7f849c")
    readonly property color colMuted: pick("overlay0", "#6c7086")
    readonly property color colSurface: pick("surface0", "#313244")
    readonly property color colSurfaceHi: pick("surface1", "#45475a")
    readonly property color colRed: pick("red", "#f38ba8")
    readonly property color colGreen: pick("green", "#a6e3a1")
    readonly property color colPeach: pick("peach", "#fab387")
    readonly property color colRedBg: Qt.tint(colBg, Qt.rgba(colRed.r, colRed.g, colRed.b, 0.14))
    readonly property color colSelText: "#ffffff"
    readonly property var colAccents: [pick("mauve", "#cba6f7"), pick("blue", "#89b4fa"), pick("sky", "#89dceb"), pick("green", "#a6e3a1"), pick("peach", "#fab387"), pick("pink", "#f5c2e7")]

    readonly property string fontFamily: "JetBrainsMonoNLNerdFontPropo"
    readonly property int fontSize: 16
    readonly property int textSize: 12
    readonly property int titleSize: 13
    readonly property int clockSize: 22

    readonly property int barHeight: 28
    readonly property int barModulePad: 11
    readonly property int barGap: 6
    readonly property int barCompactGap: 4

    readonly property int cardWidth: 360
    readonly property int cardPadX: 16
    readonly property int cardRadius: 28
    readonly property int cardGap: 12
    readonly property int cardIconCol: 42
    readonly property int cardListIndent: 34
    readonly property int cardBleed: 4
    readonly property int cardTile: 32
    readonly property int cardListTextX: 32
    readonly property int heroRowHeight: 54
    readonly property real revealFade: 0.12
    readonly property real revealPerPx: 0.018 / 32
    readonly property real revealOffsetY: -8

    readonly property int rowHeight: 30
    readonly property int controlHeight: 22
    readonly property int buttonHeight: 28
    readonly property int actionRowHeight: 40

    readonly property int radiusSm: 6
    readonly property int radiusMd: 8
    readonly property int radiusLg: 10

    readonly property int iconBarSize: 16
    readonly property real iconBarStroke: 2.0
    readonly property int iconRowSize: 18
    readonly property real iconRowStroke: 1.63
    readonly property int iconListSize: 14
    readonly property real iconListStroke: 1.20

    Process {
        running: true
        command: ["readlink", "-f", Quickshell.shellDir]
        stdout: StdioCollector {
            onStreamFinished: {
                const real = this.text.trim();
                if (real.length > 0)
                    root.paletteDir = real.replace(/\/[^\/]*$/, "") + "/palette";
            }
        }
    }

    FileView {
        path: root.paletteDir.length > 0 ? root.paletteDir + "/ACTIVE" : ""
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.flavour = text().trim()
    }

    FileView {
        path: root.flavour.length > 0 ? root.paletteDir + "/" + root.flavour + ".json" : ""
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                root.colors = JSON.parse(text()).colors || {};
            } catch (e) {
                console.warn("Theme: bad palette file", path);
            }
        }
    }
}
