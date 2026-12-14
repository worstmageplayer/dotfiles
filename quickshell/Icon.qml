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

    readonly property var volOnParts: root.isVolume ? G.build("volume", {
        sw: root.sw,
        level: root.level,
        off: false,
        dim: Theme.iconDimTrack
    }) : []

    readonly property var volOffParts: root.isVolume ? G.build("volume", {
        sw: root.sw,
        level: root.level,
        off: true,
        dim: Theme.iconDimTrack
    }) : []

    readonly property var volWaves: root.volOnParts.length > 1 ? root.volOnParts.slice(1) : []
    readonly property var volCross: root.volOffParts.length > 1 ? root.volOffParts.slice(1) : []

    readonly property var batBoltParts: root.isBattery ? G.build("battery", {
        sw: root.sw,
        level: root.batLevel,
        charging: true,
        low: false
    }).slice(-2) : []

    readonly property var btDots: root.isBluetooth ? G.build("bluetooth", {
        sw: root.sw,
        off: false,
        connected: true
    }).slice(1) : []

    readonly property var baseParts: {
        if (root.isFlexChevron)
            return [];
        if (root.isVolume)
            return root.volOnParts.length > 0 ? [root.volOnParts[0]] : [];
        if (root.isBattery)
            return G.build("battery", {
                sw: root.sw,
                level: root.batLevel,
                charging: false,
                low: root.low && !root.charging
            });
        if (root.isBrightness)
            return G.build("brightness", {
                sw: root.sw,
                level: root.briLevel
            });
        if (root.isBluetooth)
            return G.build("bluetooth", {
                sw: root.sw,
                off: false,
                connected: false
            });
        if (root.name === "wifi")
            return G.build("wifi", {
                sw: root.sw,
                level: root.off ? 1 : root.level,
                off: false,
                dim: Theme.iconDimTrack
            });
        if (root.name === "mic")
            return G.build("mic", {
                sw: root.sw,
                off: false
            });
        return G.build(root.name, {
            sw: root.sw,
            level: root.level,
            off: root.off,
            charging: root.charging,
            connected: root.connected,
            low: root.low,
            dim: Theme.iconDimTrack
        });
    }

    function tone(t) {
        if (t === "dim")
            return Theme.colSurfaceHi;
        if (t === "red")
            return Theme.colRed;
        if (t === "cut")
            return root.cutColor;
        return root.color;
    }

    function trigger() {
        if (!root.animated)
            return;
        if (root.name === "reboot")
            rebootAnim.restart();
        else if (root.name === "logout")
            logoutAnim.restart();
        else if (root.name === "suspend")
            suspendAnim.restart();
        else if (root.name === "power")
            powerAnim.restart();
        else if (root.name === "external")
            externalAnim.restart();
        else if (root.name === "chevron-left" || root.name === "chevron-right")
            chevNudgeAnim.restart();
    }

    Component.onCompleted: {
        wave0P = off ? 0 : 1;
        wave1P = off ? 0 : 1;
        crossP = off ? 1 : 0;
        ready = true;
    }

    onOffChanged: {
        if (!root.ready || !root.animated) {
            wave0P = off ? 0 : 1;
            wave1P = off ? 0 : 1;
            crossP = off ? 1 : 0;
            return;
        }
        if (root.isSlashable && root.off) {
            slashBumpAnim.restart();
        } else if (root.isVolume) {
            if (root.off) {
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
        PauseAnimation {
            duration: 65
        }
        NumberAnimation {
            target: root
            property: "bumpD"
            from: 0
            to: 1.05
            duration: 85
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: root
            property: "bumpD"
            to: -0.18
            duration: 95
            easing.type: Easing.InOutQuad
        }
        NumberAnimation {
            target: root
            property: "bumpD"
            to: 0
            duration: 80
            easing.type: Easing.OutCubic
        }
    }

    ParallelAnimation {
        id: volMuteAnim
        NumberAnimation {
            target: root
            property: "wave0P"
            to: 0
            duration: 130
            easing.type: Easing.InCubic
        }
        NumberAnimation {
            target: root
            property: "wave1P"
            to: 0
            duration: 145
            easing.type: Easing.InCubic
        }
        SequentialAnimation {
            PauseAnimation {
                duration: 105
            }
            NumberAnimation {
                target: root
                property: "crossP"
                to: 1
                duration: 170
                easing.type: Easing.OutCubic
            }
        }
    }

    ParallelAnimation {
        id: volUnmuteAnim
        NumberAnimation {
            target: root
            property: "crossP"
            to: 0
            duration: 120
            easing.type: Easing.InCubic
        }
        SequentialAnimation {
            PauseAnimation {
                duration: 80
            }
            NumberAnimation {
                target: root
                property: "wave0P"
                to: 1
                duration: 160
                easing.type: Easing.OutCubic
            }
        }
        SequentialAnimation {
            PauseAnimation {
                duration: 115
            }
            NumberAnimation {
                target: root
                property: "wave1P"
                to: 1
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
    }

    SequentialAnimation {
        id: rebootAnim
        NumberAnimation {
            target: root
            property: "actionRot"
            from: 0
            to: 360
            duration: 480
            easing.type: Easing.OutCubic
        }
        PropertyAction {
            target: root
            property: "actionRot"
            value: 0
        }
    }

    SequentialAnimation {
        id: logoutAnim
        NumberAnimation {
            target: root
            property: "partX"
            from: 0
            to: 2.6
            duration: 130
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: root
            property: "partX"
            to: 0
            duration: 210
            easing.type: Easing.OutCubic
        }
    }

    SequentialAnimation {
        id: suspendAnim
        NumberAnimation {
            target: root
            property: "actionRot"
            from: 0
            to: -18
            duration: 180
            easing.type: Easing.InOutQuad
        }
        NumberAnimation {
            target: root
            property: "actionRot"
            to: 4
            duration: 190
            easing.type: Easing.InOutQuad
        }
        NumberAnimation {
            target: root
            property: "actionRot"
            to: 0
            duration: 150
            easing.type: Easing.OutQuad
        }
    }

    SequentialAnimation {
        id: powerAnim
        NumberAnimation {
            target: root
            property: "partY"
            from: 0
            to: 2.0
            duration: 105
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: root
            property: "partY"
            to: 0
            duration: 195
            easing.type: Easing.OutCubic
        }
    }

    SequentialAnimation {
        id: externalAnim
        NumberAnimation {
            target: root
            property: "extD"
            from: 0
            to: 1.6
            duration: 105
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: root
            property: "extD"
            to: 0
            duration: 195
            easing.type: Easing.OutCubic
        }
    }

    SequentialAnimation {
        id: chevNudgeAnim
        NumberAnimation {
            target: root
            property: "wholeX"
            from: 0
            to: root.name === "chevron-left" ? -2.0 : 2.0
            duration: 85
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: root
            property: "wholeX"
            to: 0
            duration: 125
            easing.type: Easing.OutCubic
        }
    }

    implicitWidth: size
    implicitHeight: size

    Item {
        id: stage
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft

        Item {
            id: bodyGroup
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

                Shape {
                    id: part
                    required property int index
                    readonly property var p: root.baseParts[index] ?? ({ d: "", mode: "stroke", tone: "main", w: 0 })

                    width: 24
                    height: 24
                    preferredRendererType: Shape.CurveRenderer
                    transform: Translate {
                        x: (root.name === "logout" && part.index >= 1 ? root.partX : 0) + (root.name === "external" && part.index >= 1 ? root.extD : 0)
                        y: (root.name === "power" && part.index === 1 ? root.partY : 0) + (root.name === "external" && part.index >= 1 ? -root.extD : 0)
                    }

                    ShapePath {
                        strokeColor: part.p.mode === "fill" ? "transparent" : root.tone(part.p.tone)
                        fillColor: part.p.mode === "stroke" ? "transparent" : root.tone(part.p.tone)
                        strokeWidth: part.p.mode === "fill" ? -1 : part.p.w
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin

                        PathSvg {
                            path: part.p.d
                        }
                    }
                }
            }

            Repeater {
                model: root.volWaves.length

                Shape {
                    id: wavePart
                    required property int index
                    readonly property var p: root.volWaves[index] ?? ({ d: "", mode: "stroke", tone: "main", w: 0 })
                    readonly property real wp: index === 0 ? root.wave0P : root.wave1P
                    readonly property real minS: index === 0 ? 0.32 : 0.28

                    width: 24
                    height: 24
                    opacity: wp
                    visible: wp > 0.01
                    preferredRendererType: Shape.CurveRenderer
                    transform: Scale {
                        origin.x: 10
                        origin.y: 12
                        xScale: wavePart.minS + (1 - wavePart.minS) * wavePart.wp
                        yScale: wavePart.minS + (1 - wavePart.minS) * wavePart.wp
                    }

                    ShapePath {
                        strokeColor: root.tone(wavePart.p.tone)
                        fillColor: "transparent"
                        strokeWidth: wavePart.p.w
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin

                        PathSvg {
                            path: wavePart.p.d
                        }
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

                    Shape {
                        id: crossPart
                        required property int index
                        readonly property var p: root.volCross[index] ?? ({ d: "", mode: "stroke", tone: "main", w: 0 })

                        width: 24
                        height: 24
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            strokeColor: root.tone(crossPart.p.tone)
                            fillColor: "transparent"
                            strokeWidth: crossPart.p.w
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin

                            PathSvg {
                                path: crossPart.p.d
                            }
                        }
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

                    Shape {
                        id: boltPart
                        required property int index
                        readonly property var p: root.batBoltParts[index] ?? ({ d: "", mode: "both", tone: "main", w: 0 })

                        width: 24
                        height: 24
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            strokeColor: root.tone(boltPart.p.tone)
                            fillColor: root.tone(boltPart.p.tone)
                            strokeWidth: boltPart.p.w
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin

                            PathSvg {
                                path: boltPart.p.d
                            }
                        }
                    }
                }
            }

            Repeater {
                model: root.btDots.length

                Shape {
                    id: dotPart
                    required property int index
                    readonly property var p: root.btDots[index] ?? ({ d: "", mode: "fill", tone: "main", w: 0 })

                    width: 24
                    height: 24
                    opacity: root.connP
                    visible: root.isBluetooth && root.connP > 0.005
                    preferredRendererType: Shape.CurveRenderer
                    transform: Translate {
                        x: (dotPart.index === 0 ? 4 : -4) * (1 - root.connP)
                    }

                    ShapePath {
                        strokeColor: "transparent"
                        fillColor: root.tone(dotPart.p.tone)
                        strokeWidth: -1

                        PathSvg {
                            path: dotPart.p.d
                        }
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
                    PathLine {
                        x: 12
                        y: 15 - 6 * root.flexP
                    }
                    PathLine {
                        x: 18
                        y: 9 + 6 * root.flexP
                    }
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
                PathLine {
                    x: 4 + 16 * root.slashP
                    y: 4 + 16 * root.slashP
                }
            }

            ShapePath {
                strokeColor: root.color
                fillColor: "transparent"
                strokeWidth: root.sw
                capStyle: ShapePath.RoundCap
                startX: 4
                startY: 4
                PathLine {
                    x: 4 + 16 * root.slashP
                    y: 4 + 16 * root.slashP
                }
            }
        }
    }
}
