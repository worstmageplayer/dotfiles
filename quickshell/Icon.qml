import QtQuick
import QtQuick.Shapes
import "./"
import "IconGeometry.js" as G

Item {
    id: root

    property string name: ""
    property real size: 16
    property real strokeWidth: 2
    property color color: Theme.colFg
    property color cutColor: Theme.colBg
    property real level: 1
    property bool off: false
    property bool charging: false
    property bool connected: false
    property bool low: false

    readonly property var parts: G.build(name, {
        sw: strokeWidth * 24 / Math.max(1, size),
        level: level,
        off: off,
        charging: charging,
        connected: connected,
        low: low,
        dim: Theme.iconDimTrack
    })

    function tone(t) {
        if (t === "dim") return Theme.colSurfaceHi
        if (t === "red") return Theme.colRed
        if (t === "cut") return root.cutColor
        return root.color
    }

    implicitWidth: size
    implicitHeight: size

    Repeater {
        model: root.parts.length

        Shape {
            id: part

            required property int index
            readonly property var p: root.parts[index] ?? ({ d: "", mode: "stroke", tone: "main", w: 0 })

            width: 24
            height: 24
            scale: root.size / 24
            transformOrigin: Item.TopLeft
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: part.p.mode === "fill" ? "transparent" : root.tone(part.p.tone)
                fillColor: part.p.mode === "stroke" ? "transparent" : root.tone(part.p.tone)
                strokeWidth: part.p.mode === "fill" ? -1 : part.p.w
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin

                PathSvg { path: part.p.d }
            }
        }
    }
}
