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
    property bool awake: false
    property bool flipped: false
    property bool animated: true

    property bool ready: false
    property real _prevLevel: 1
    property real bumpD: 0
    property real actionRot: 0
    property real partX: 0
    property real partY: 0
    property real extD: 0
    property real wholeX: 0
    property real refreshKick: 0
    property real wave0P: 1
    property real wave1P: 1
    property real crossP: 0
    property real awakeCy: 6.5
    property real awakeWP: 0
    property real awakeHP: 0
    property real awakeArcP: 0
    property real awakeRingY: 0
    property real awakeGlowP: 0

    readonly property real sw: strokeWidth * 24 / Math.max(1, size)
    readonly property bool isSlashable: name === "wifi" || name === "mic" || name === "bluetooth" || name === "equalizer" || name === "keep-awake" || name === "vpn"
    readonly property bool isVolume: name === "volume"
    readonly property bool isBattery: name === "battery"
    readonly property bool isBrightness: name === "brightness"
    readonly property bool isBluetooth: name === "bluetooth"
    readonly property bool isPower: name === "power"
    readonly property bool isFlexChevron: name === "chevron-down"
    readonly property bool isRefresh: name === "refresh"
    readonly property bool isScale: name === "scale"
    readonly property bool isPowerMode: name === "power-mode"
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

    property real refreshP: root.level
    Behavior on refreshP {
        enabled: root.ready && root.animated && root.isRefresh
        NumberAnimation {
            duration: 230
            easing.type: Easing.OutBack
            easing.overshoot: 1.3
        }
    }

    property real scaleP: root.level
    Behavior on scaleP {
        enabled: root.ready && root.animated && root.isScale
        NumberAnimation {
            duration: 240
            easing.type: Easing.OutBack
            easing.overshoot: 1.5
        }
    }

    property real powerModeP: root.level
    Behavior on powerModeP {
        enabled: root.ready && root.animated && root.isPowerMode
        NumberAnimation {
            duration: 260
            easing.type: Easing.OutBack
            easing.overshoot: 1.5
        }
    }

    readonly property var volOnParts: isVolume ? G.build("volume", { sw: sw, level: level, off: false }) : []
    readonly property var volOffParts: isVolume ? G.build("volume", { sw: sw, level: 0, off: true }) : []
    readonly property var volWaves: volOnParts.length > 1 ? volOnParts.slice(1) : []
    readonly property var volCross: volOffParts.length > 1 ? volOffParts.slice(1) : []
    readonly property var batBoltParts: isBattery ? G.build("battery", { sw: sw, level: 0, charging: true, low: false }).slice(-2) : []
    readonly property var btDots: isBluetooth ? G.build("bluetooth", { sw: sw, off: false, connected: true }).slice(1) : []

    readonly property var baseParts: {
        if (isFlexChevron || isPower || isRefresh || isScale || isPowerMode)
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
            return G.build("wifi", { sw: sw, level: off ? 1 : level, off: false });
        if (name === "mic")
            return G.build("mic", { sw: sw, off: false });
        if (name === "equalizer")
            return G.build("equalizer", { sw: sw, off: false });
        if (name === "keep-awake")
            return G.build("keep-awake", { sw: sw, off: off });
        if (name === "vpn")
            return G.build("vpn", { sw: sw, off: false, connected: connected });
        return G.build(name, { sw: sw, level: level, off: off, charging: charging, connected: connected, low: low });
    }

    function tone(t) {
        if (t === "red")
            return Theme.colRed;
        if (t === "peach")
            return Theme.colPeach;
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
        _prevLevel = level;
        wave0P = off ? 0 : 1;
        wave1P = off ? 0 : 1;
        crossP = off ? 1 : 0;
        awakeCy = awake ? 12.0 : 6.5;
        awakeWP = awake ? 1 : 0;
        awakeHP = awake ? 1 : 0;
        awakeArcP = awake ? 1 : 0;
        awakeRingY = 0;
        awakeGlowP = awake ? 1 : 0;
        ready = true;
    }

    onLevelChanged: {
        if (ready && animated && isRefresh && Math.abs(level - _prevLevel) > 0.01) {
            refreshKickAnim.peak = level > _prevLevel ? 1.8 : -1.2;
            refreshKickAnim.restart();
        }
        _prevLevel = level;
    }

    onAwakeChanged: {
        if (!ready || !animated || !isPower) {
            awakeCy = awake ? 12.0 : 6.5;
            awakeWP = awake ? 1 : 0;
            awakeHP = awake ? 1 : 0;
            awakeArcP = awake ? 1 : 0;
            awakeRingY = 0;
            awakeGlowP = awake ? 1 : 0;
            return;
        }
        if (awake) {
            awakeOffAnim.stop();
            awakeOnAnim.restart();
        } else {
            awakeOnAnim.stop();
            awakeOffAnim.restart();
        }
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

    SequentialAnimation {
        id: refreshKickAnim
        property real peak: 1.8
        NumberAnimation { target: root; property: "refreshKick"; from: 0; to: refreshKickAnim.peak; duration: 90; easing.type: Easing.OutCubic }
        NumberAnimation { target: root; property: "refreshKick"; to: 0; duration: 150; easing.type: Easing.OutCubic }
    }

    ParallelAnimation {
        id: awakeOnAnim
        NumberAnimation { target: root; property: "awakeCy"; to: 12.0; duration: 160; easing.type: Easing.InQuad }
        NumberAnimation { target: root; property: "awakeWP"; to: 1.0; duration: 170; easing.type: Easing.InOutQuad }
        NumberAnimation { target: root; property: "awakeHP"; to: 1.0; duration: 170; easing.type: Easing.InOutQuad }
        SequentialAnimation {
            PauseAnimation { duration: 145 }
            NumberAnimation { target: root; property: "awakeRingY"; to: 1.8; duration: 60; easing.type: Easing.OutQuad }
            NumberAnimation { target: root; property: "awakeRingY"; to: -0.45; duration: 80; easing.type: Easing.InOutQuad }
            NumberAnimation { target: root; property: "awakeRingY"; to: 0; duration: 80; easing.type: Easing.OutCubic }
        }
        SequentialAnimation {
            PauseAnimation { duration: 135 }
            NumberAnimation { target: root; property: "awakeArcP"; to: 1; duration: 180; easing.type: Easing.OutCubic }
        }
        SequentialAnimation {
            PauseAnimation { duration: 220 }
            NumberAnimation { target: root; property: "awakeGlowP"; to: 1; duration: 200; easing.type: Easing.InOutQuad }
        }
    }

    ParallelAnimation {
        id: awakeOffAnim
        NumberAnimation { target: root; property: "awakeGlowP"; to: 0; duration: 120; easing.type: Easing.InOutQuad }
        SequentialAnimation {
            PauseAnimation { duration: 40 }
            NumberAnimation { target: root; property: "awakeCy"; to: 6.5; duration: 160; easing.type: Easing.OutCubic }
        }
        SequentialAnimation {
            PauseAnimation { duration: 40 }
            NumberAnimation { target: root; property: "awakeWP"; to: 0; duration: 160; easing.type: Easing.OutCubic }
        }
        SequentialAnimation {
            PauseAnimation { duration: 40 }
            NumberAnimation { target: root; property: "awakeHP"; to: 0; duration: 160; easing.type: Easing.OutCubic }
        }
        SequentialAnimation {
            PauseAnimation { duration: 110 }
            NumberAnimation { target: root; property: "awakeArcP"; to: 0; duration: 180; easing.type: Easing.OutCubic }
        }
        SequentialAnimation {
            PauseAnimation { duration: 110 }
            NumberAnimation { target: root; property: "awakeRingY"; to: -1.4; duration: 55; easing.type: Easing.OutQuad }
            NumberAnimation { target: root; property: "awakeRingY"; to: 0.3; duration: 75; easing.type: Easing.InOutQuad }
            NumberAnimation { target: root; property: "awakeRingY"; to: 0; duration: 75; easing.type: Easing.OutCubic }
        }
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

            Loader {
                active: root.isFlexChevron
                width: 24
                height: 24
                sourceComponent: flexChevronComp
            }

            Loader {
                active: root.isPower
                width: 24
                height: 24
                sourceComponent: powerComp
            }

            Loader {
                active: root.isRefresh
                width: 24
                height: 24
                sourceComponent: refreshComp
            }

            Loader {
                active: root.isScale
                width: 24
                height: 24
                sourceComponent: scaleComp
            }

            Loader {
                active: root.isPowerMode
                width: 24
                height: 24
                sourceComponent: powerModeComp
            }
        }

        Loader {
            active: root.isSlashable
            width: 24
            height: 24
            sourceComponent: slashComp
        }
    }

    Component {
        id: flexChevronComp

        Shape {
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

    Component {
        id: powerComp

        Item {
            width: 24
            height: 24
            transform: Translate {
                y: root.awakeRingY
            }

            Shape {
                width: 24
                height: 24
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: root.color
                    fillColor: "transparent"
                    strokeWidth: root.sw
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        centerX: 12
                        centerY: 12
                        radiusX: 8
                        radiusY: 8
                        startAngle: -52 - 38 * root.awakeArcP
                        sweepAngle: 284 + 76 * root.awakeArcP
                        moveToStart: true
                    }
                }
            }

            Rectangle {
                readonly property real stemW: Math.max(1.5, root.sw + (6.8 - root.sw) * root.awakeWP)
                readonly property real stemH: Math.max(1.5, (8.0 + root.sw) + (6.8 - (8.0 + root.sw)) * root.awakeHP)
                x: 12 - stemW / 2
                y: root.awakeCy - stemH / 2 + root.partY
                width: stemW
                height: stemH
                radius: Math.min(stemW, stemH) / 2
                antialiasing: true
                color: Qt.rgba(
                    root.color.r + (Theme.colPeach.r - root.color.r) * root.awakeGlowP,
                    root.color.g + (Theme.colPeach.g - root.color.g) * root.awakeGlowP,
                    root.color.b + (Theme.colPeach.b - root.color.b) * root.awakeGlowP,
                    root.color.a + (Theme.colPeach.a - root.color.a) * root.awakeGlowP
                )
            }
        }
    }

    Component {
        id: refreshComp

        Item {
            id: refreshItem
            width: 24
            height: 24
            readonly property real t2: Math.max(0, Math.min(1, root.refreshP))

            Shape {
                width: 24
                height: 24
                preferredRendererType: Shape.CurveRenderer
                transform: Translate {
                    x: root.refreshKick - 1.5 * (1 - refreshItem.t2)
                }

                ShapePath {
                    strokeColor: root.color
                    fillColor: "transparent"
                    strokeWidth: root.sw
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin

                    PathSvg {
                        path: "M13 5L18.5 5A2.5 2.5 0 0 1 21 7.5L21 16.5A2.5 2.5 0 0 1 18.5 19L13 19A2.5 2.5 0 0 1 10.5 16.5L10.5 7.5A2.5 2.5 0 0 1 13 5Z"
                    }
                }
            }

            Shape {
                width: 24
                height: 24
                opacity: 0.74
                preferredRendererType: Shape.CurveRenderer
                transform: Translate {
                    x: root.refreshKick * 0.45 - 1.5 * (1 - refreshItem.t2)
                }

                ShapePath {
                    strokeColor: root.color
                    fillColor: "transparent"
                    strokeWidth: root.sw
                    capStyle: ShapePath.RoundCap
                    startX: 7
                    startY: 7.2
                    PathLine { x: 7; y: 16.8 }
                }
            }

            Shape {
                visible: refreshItem.t2 > 0.01
                width: 24
                height: 24
                opacity: 0.46 * refreshItem.t2
                preferredRendererType: Shape.CurveRenderer
                transform: Translate {
                    x: 6.2 - 2.7 * root.refreshP - 1.5 * (1 - refreshItem.t2)
                }

                ShapePath {
                    strokeColor: root.color
                    fillColor: "transparent"
                    strokeWidth: root.sw
                    capStyle: ShapePath.RoundCap
                    startX: 0
                    startY: 9.4
                    PathLine { x: 0; y: 14.6 }
                }
            }
        }
    }

    Component {
        id: scaleComp

        Item {
            id: scaleItem
            width: 24
            height: 24
            readonly property real tipD: 6.4 + root.scaleP * 3.8
            readonly property real tailD: 1.8 + root.scaleP * 0.7
            readonly property real d45: 0.70710678
            readonly property real tx1: 12 + tipD * d45
            readonly property real ty1: 12 - tipD * d45
            readonly property real sx1: 12 + tailD * d45
            readonly property real sy1: 12 - tailD * d45
            readonly property real tx2: 12 - tipD * d45
            readonly property real ty2: 12 + tipD * d45
            readonly property real sx2: 12 - tailD * d45
            readonly property real sy2: 12 + tailD * d45

            Shape {
                width: 24
                height: 24
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: root.color
                    fillColor: "transparent"
                    strokeWidth: root.sw
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    startX: scaleItem.sx1
                    startY: scaleItem.sy1
                    PathLine { x: scaleItem.tx1; y: scaleItem.ty1 }
                }

                ShapePath {
                    strokeColor: root.color
                    fillColor: "transparent"
                    strokeWidth: root.sw
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    startX: scaleItem.tx1 - 0.500
                    startY: scaleItem.ty1 + 4.069
                    PathLine { x: scaleItem.tx1; y: scaleItem.ty1 }
                    PathLine { x: scaleItem.tx1 - 4.069; y: scaleItem.ty1 + 0.500 }
                }

                ShapePath {
                    strokeColor: root.color
                    fillColor: "transparent"
                    strokeWidth: root.sw
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    startX: scaleItem.sx2
                    startY: scaleItem.sy2
                    PathLine { x: scaleItem.tx2; y: scaleItem.ty2 }
                }

                ShapePath {
                    strokeColor: root.color
                    fillColor: "transparent"
                    strokeWidth: root.sw
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    startX: scaleItem.tx2 + 0.500
                    startY: scaleItem.ty2 - 4.069
                    PathLine { x: scaleItem.tx2; y: scaleItem.ty2 }
                    PathLine { x: scaleItem.tx2 + 4.069; y: scaleItem.ty2 - 0.500 }
                }
            }
        }
    }

    Component {
        id: powerModeComp

        Item {
            id: powerModeItem
            width: 24
            height: 24
            readonly property real deg: -54 + root.powerModeP * 108
            readonly property real rad: (deg - 90) * Math.PI / 180
            readonly property real prog: Math.max(0, Math.min(1, (deg + 54) / 108))

            Shape {
                width: 24
                height: 24
                opacity: 0.28
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: root.color
                    fillColor: "transparent"
                    strokeWidth: root.sw
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        centerX: 12
                        centerY: 13.8
                        radiusX: 8.2
                        radiusY: 8.2
                        startAngle: 148
                        sweepAngle: 244
                        moveToStart: true
                    }
                }
            }

            Shape {
                width: 24
                height: 24
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: root.color
                    fillColor: "transparent"
                    strokeWidth: root.sw
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        centerX: 12
                        centerY: 13.8
                        radiusX: 8.2
                        radiusY: 8.2
                        startAngle: 148
                        sweepAngle: Math.max(0, Math.min(244, 122 + powerModeItem.deg))
                        moveToStart: true
                    }
                }

                ShapePath {
                    strokeColor: root.color
                    fillColor: "transparent"
                    strokeWidth: root.sw
                    capStyle: ShapePath.RoundCap
                    startX: 12
                    startY: 13.8
                    PathLine {
                        x: 12 + 5.7 * Math.cos(powerModeItem.rad)
                        y: 13.8 + 5.7 * Math.sin(powerModeItem.rad)
                    }
                }
            }

            Rectangle {
                x: 12 - 1.75
                y: 13.8 - 1.75
                width: 3.5
                height: 3.5
                radius: 1.75
                color: root.color
                antialiasing: true
            }
        }
    }

    Component {
        id: slashComp

        Shape {
            visible: root.slashP > 0.005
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
