import QtQuick
import QtQuick.Shapes
import qs
import "IconGeometry.js" as G

Item {
    id: root

    property string name: ""
    property real size: Theme.iconBarSize
    property real strokeWidth: Theme.iconBarStroke
    property color color: Theme.colFg
    property color cutColor: Theme.colBg
    property real level: 1
    property bool off: false
    property bool charging: false
    property bool connected: false
    property bool low: false
    property bool flipped: false
    property bool animated: true

    property bool ready: false
    property real bumpD: 0
    property real actionRot: 0
    property real partX: 0
    property real partY: 0
    property real extD: 0
    property real wholeX: 0
    property real wave0P: 1
    property real wave1P: 1
    property real crossP: 0

    readonly property real sw: strokeWidth * 24 / Math.max(1, size)
    readonly property bool isSlashable: name === "wifi" || name === "mic" || name === "bluetooth"
    readonly property bool isVolume: name === "volume"
    readonly property bool isBattery: name === "battery"
    readonly property bool isBrightness: name === "brightness"
    readonly property bool isBluetooth: name === "bluetooth"
    readonly property bool isFlexChevron: name === "chevron-down"
    readonly property real rotOriginX: name === "reboot" ? 12.42 : name === "suspend" ? 12.66 : 12
    readonly property real rotOriginY: name === "reboot" ? 12.67 : name === "suspend" ? 11.43 : 12

    property real batLevel: root.level
    Behavior on batLevel {
        enabled: root.ready && root.animated && root.isBattery
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    property real briLevel: root.level
    Behavior on briLevel {
        enabled: root.ready && root.animated && root.isBrightness
        NumberAnimation {
            duration: 120
            easing.type: Easing.OutCubic
        }
    }

    property real slashP: root.isSlashable && root.off ? 1 : 0
    Behavior on slashP {
        enabled: root.ready && root.animated
        NumberAnimation {
            duration: 190
            easing.type: Easing.OutCubic
        }
    }

    property real boltP: root.isBattery && root.charging ? 1 : 0
    Behavior on boltP {
        enabled: root.ready && root.animated
        NumberAnimation {
            duration: 190
            easing.type: Easing.InOutQuad
        }
    }

    property real connP: root.isBluetooth && root.connected && !root.off ? 1 : 0
    Behavior on connP {
        enabled: root.ready && root.animated
        NumberAnimation {
            duration: 190
            easing.type: Easing.OutCubic
        }
    }

    property real flexP: root.flipped ? 1 : 0
    Behavior on flexP {
        enabled: root.ready && root.animated
        NumberAnimation {
            duration: 220
            easing.type: Easing.OutCubic
        }
    }

    readonly property var volOnParts: isVolume ? G.build("volume", { sw: sw, level: level, off: false, dim: Theme.iconDimTrack }) : []
    readonly property var volOffParts: isVolume ? G.build("volume", { sw: sw, level: level, off: true, dim: Theme.iconDimTrack }) : []
    readonly property var volWaves: volOnParts.length > 1 ? volOnParts.slice(1) : []
    readonly property var volCross: volOffParts.length > 1 ? volOffParts.slice(1) : []
    readonly property var batBoltParts: isBattery ? G.build("battery", { sw: sw, level: batLevel, charging: true, low: false }).slice(-2) : []
    readonly property var btDots: isBluetooth ? G.build("bluetooth", { sw: sw, off: false, connected: true }).slice(1) : []

    readonly property var baseParts: {
        if (isFlexChevron)
            return [];
        if (isVolume)
            return volOnParts.length > 0 ? [volOnParts[0]] : [];
        if (isBattery)
            return G.build("battery", { sw: sw, level: batLevel, charging: false, low: low && !charging });
        if (isBrightness)
            return G.build("brightness", { sw: sw, level: briLevel });
        if (isBluetooth)
            return G.build("bluetooth", { sw: sw, off: false, connected: false });
        if (name === "wifi")
            return G.build("wifi", { sw: sw, level: off ? 1 : level, off: false, dim: Theme.iconDimTrack });
        if (name === "mic")
            return G.build("mic", { sw: sw, off: false });
        return G.build(name, { sw: sw, level: level, off: off, charging: charging, connected: connected, low: low, dim: Theme.iconDimTrack });
    }

    function tone(t) {
        if (t === "dim")
            return Theme.colSurfaceHi;
        if (t === "red")
            return Theme.colRed;
        if (t === "cut")
            return cutColor;
        return color;
    }

    function trigger() {
        if (!animated)
            return;
        if (name === "reboot")
            rebootAnim.restart();
        else if (name === "logout")
            logoutAnim.restart();
        else if (name === "suspend")
            suspendAnim.restart();
        else if (name === "power")
            powerAnim.restart();
        else if (name === "external")
            externalAnim.restart();
        else if (name === "chevron-left" || name === "chevron-right")
            chevNudgeAnim.restart();
    }

    Component.onCompleted: {
        wave0P = off ? 0 : 1;
        wave1P = off ? 0 : 1;
        crossP = off ? 1 : 0;
        ready = true;
    }

    onOffChanged: {
        if (!ready || !animated) {
            wave0P = off ? 0 : 1;
            wave1P = off ? 0 : 1;
            crossP = off ? 1 : 0;
            return;
        }
        if (isSlashable && off) {
            slashBumpAnim.restart();
        } else if (isVolume) {
            if (off) {
                volUnmuteAnim.stop();
                volMuteAnim.restart();
            } else {
                volMuteAnim.stop();
                volUnmuteAnim.restart();
            }
        }
    }

    SequentialAnimation {
        id: slashBumpAnim
        PauseAnimation { duration: 65 }
        NumberAnimation { target: root; property: "bumpD"; from: 0; to: 1.05; duration: 85; easing.type: Easing.OutCubic }
        NumberAnimation { target: root; property: "bumpD"; to: -0.18; duration: 95; easing.type: Easing.InOutQuad }
        NumberAnimation { target: root; property: "bumpD"; to: 0; duration: 80; easing.type: Easing.OutCubic }
    }

    ParallelAnimation {
        id: volMuteAnim
        NumberAnimation { target: root; property: "wave0P"; to: 0; duration: 130; easing.type: Easing.InCubic }
        NumberAnimation { target: root; property: "wave1P"; to: 0; duration: 145; easing.type: Easing.InCubic }
        SequentialAnimation {
            PauseAnimation { duration: 105 }
            NumberAnimation { target: root; property: "crossP"; to: 1; duration: 170; easing.type: Easing.OutCubic }
        }
    }

    ParallelAnimation {
        id: volUnmuteAnim
        NumberAnimation { target: root; property: "crossP"; to: 0; duration: 120; easing.type: Easing.InCubic }
        SequentialAnimation {
            PauseAnimation { duration: 80 }
            NumberAnimation { target: root; property: "wave0P"; to: 1; duration: 160; easing.type: Easing.OutCubic }
        }
        SequentialAnimation {
            PauseAnimation { duration: 115 }
            NumberAnimation { target: root; property: "wave1P"; to: 1; duration: 180; easing.type: Easing.OutCubic }
        }
    }

    SequentialAnimation {
        id: rebootAnim
        NumberAnimation { target: root; property: "actionRot"; from: 0; to: 360; duration: 480; easing.type: Easing.OutCubic }
        PropertyAction { target: root; property: "actionRot"; value: 0 }
    }

    SequentialAnimation {
        id: logoutAnim
        NumberAnimation { target: root; property: "partX"; from: 0; to: 2.6; duration: 130; easing.type: Easing.OutCubic }
        NumberAnimation { target: root; property: "partX"; to: 0; duration: 210; easing.type: Easing.OutCubic }
    }

    SequentialAnimation {
        id: suspendAnim
        NumberAnimation { target: root; property: "actionRot"; from: 0; to: -18; duration: 180; easing.type: Easing.InOutQuad }
        NumberAnimation { target: root; property: "actionRot"; to: 4; duration: 190; easing.type: Easing.InOutQuad }
        NumberAnimation { target: root; property: "actionRot"; to: 0; duration: 150; easing.type: Easing.OutQuad }
    }

    SequentialAnimation {
        id: powerAnim
        NumberAnimation { target: root; property: "partY"; from: 0; to: 2.0; duration: 105; easing.type: Easing.OutCubic }
        NumberAnimation { target: root; property: "partY"; to: 0; duration: 195; easing.type: Easing.OutCubic }
    }

    SequentialAnimation {
        id: externalAnim
        NumberAnimation { target: root; property: "extD"; from: 0; to: 1.6; duration: 105; easing.type: Easing.OutCubic }
        NumberAnimation { target: root; property: "extD"; to: 0; duration: 195; easing.type: Easing.OutCubic }
    }

    SequentialAnimation {
        id: chevNudgeAnim
        NumberAnimation { target: root; property: "wholeX"; from: 0; to: root.name === "chevron-left" ? -2.0 : 2.0; duration: 85; easing.type: Easing.OutCubic }
        NumberAnimation { target: root; property: "wholeX"; to: 0; duration: 125; easing.type: Easing.OutCubic }
    }

    implicitWidth: size
    implicitHeight: size

    Item {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft

        Item {
            width: 24
            height: 24
            transform: [
                Rotation {
                    origin.x: root.rotOriginX
                    origin.y: root.rotOriginY
                    angle: root.actionRot + (root.isBrightness ? root.briLevel * 45 : 0)
                },
                Translate {
                    x: root.bumpD + root.wholeX
                    y: root.bumpD
                }
            ]

            Repeater {
                model: root.baseParts.length

                VectorPart {
                    id: part
                    required property int index
                    spec: root.baseParts[index]
                    transform: Translate {
                        x: (root.name === "logout" && part.index >= 1 ? root.partX : 0) + (root.name === "external" && part.index >= 1 ? root.extD : 0)
                        y: (root.name === "power" && part.index === 1 ? root.partY : 0) + (root.name === "external" && part.index >= 1 ? -root.extD : 0)
                    }
                }
            }

            Repeater {
                model: root.volWaves.length

                VectorPart {
                    id: wavePart
                    required property int index
                    readonly property real wp: index === 0 ? root.wave0P : root.wave1P
                    readonly property real minS: index === 0 ? 0.32 : 0.28
                    spec: root.volWaves[index]
                    opacity: wp
                    visible: wp > 0.01
                    transform: Scale {
                        origin.x: 10
                        origin.y: 12
                        xScale: wavePart.minS + (1 - wavePart.minS) * wavePart.wp
                        yScale: wavePart.minS + (1 - wavePart.minS) * wavePart.wp
                    }
                }
            }

            Item {
                width: 24
                height: 24
                opacity: root.crossP
                visible: root.isVolume && root.crossP > 0.01
                transform: [
                    Scale {
                        origin.x: 13
                        origin.y: 12
                        xScale: 0.45 + 0.55 * root.crossP
                        yScale: 0.45 + 0.55 * root.crossP
                    },
                    Translate {
                        x: -3.5 * (1 - root.crossP)
                    }
                ]

                Repeater {
                    model: root.volCross.length

                    VectorPart {
                        required property int index
                        spec: root.volCross[index]
                    }
                }
            }

            Item {
                width: 24
                height: 24
                opacity: root.boltP
                visible: root.isBattery && root.boltP > 0.005

                Repeater {
                    model: root.batBoltParts.length

                    VectorPart {
                        required property int index
                        spec: root.batBoltParts[index]
                    }
                }
            }

            Repeater {
                model: root.btDots.length

                VectorPart {
                    id: dotPart
                    required property int index
                    spec: root.btDots[index]
                    opacity: root.connP
                    visible: root.isBluetooth && root.connP > 0.005
                    transform: Translate {
                        x: (dotPart.index === 0 ? 4 : -4) * (1 - root.connP)
                    }
                }
            }

            Shape {
                visible: root.isFlexChevron
                width: 24
                height: 24
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: root.color
                    fillColor: "transparent"
                    strokeWidth: root.sw
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    startX: 6
                    startY: 9 + 6 * root.flexP
                    PathLine { x: 12; y: 15 - 6 * root.flexP }
                    PathLine { x: 18; y: 9 + 6 * root.flexP }
                }
            }
        }

        Shape {
            visible: root.isSlashable && root.slashP > 0.005
            width: 24
            height: 24
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: root.cutColor
                fillColor: "transparent"
                strokeWidth: root.sw * 2
                capStyle: ShapePath.RoundCap
                startX: 4
                startY: 4
                PathLine { x: 4 + 16 * root.slashP; y: 4 + 16 * root.slashP }
            }

            ShapePath {
                strokeColor: root.color
                fillColor: "transparent"
                strokeWidth: root.sw
                capStyle: ShapePath.RoundCap
                startX: 4
                startY: 4
                PathLine { x: 4 + 16 * root.slashP; y: 4 + 16 * root.slashP }
            }
        }
    }

    component VectorPart: Shape {
        id: vp
        property var spec: null
        readonly property var p: spec ?? ({ d: "", mode: "stroke", tone: "main", w: 0 })

        width: 24
        height: 24
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: vp.p.mode === "fill" ? "transparent" : root.tone(vp.p.tone)
            fillColor: vp.p.mode === "stroke" ? "transparent" : root.tone(vp.p.tone)
            strokeWidth: vp.p.mode === "fill" ? -1 : vp.p.w
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: vp.p.d
            }
        }
    }
}
