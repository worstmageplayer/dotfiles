import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win

    required property var launcher

    screen: launcher.targetScreen
    visible: true
    color: "transparent"
    surfaceFormat.opaque: false
    implicitWidth: launcher.shown ? launcher.layerWidth : 1
    anchors {
        top: true
        bottom: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-launcher-glass"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}

    ShaderEffect {
        anchors.fill: parent
        visible: win.launcher.shown && status === ShaderEffect.Compiled
        fragmentShader: Qt.resolvedUrl("shaders/launcher_mask.frag.qsb")

        property vector2d area: Qt.vector2d(width, height)
        property vector4d pill: win.launcher.pillGeo
        property vector4d card: win.launcher.cardGeo
        property vector4d sel: win.launcher.selGeo
        property vector4d shape: Qt.vector4d(0, win.launcher.cardRadius, win.launcher.cardPower, win.launcher.pillPow)
        property vector4d f0: win.launcher.fallBoxes[0]
        property vector4d f1: win.launcher.fallBoxes[1]
        property vector4d f2: win.launcher.fallBoxes[2]
        property vector4d f3: win.launcher.fallBoxes[3]
        property vector4d f4: win.launcher.fallBoxes[4]
        property vector4d f5: win.launcher.fallBoxes[5]
        property vector4d f6: win.launcher.fallBoxes[6]
        property vector4d f7: win.launcher.fallBoxes[7]
        property vector4d fr0: win.launcher.fallRot0
        property vector4d fr1: win.launcher.fallRot1
        property vector4d ff0: win.launcher.fallFade0
        property vector4d ff1: win.launcher.fallFade1
        property vector4d tint: Qt.vector4d(0x1e / 255, 0x1e / 255, 0x2e / 255, 1)
        property real pillOn: win.launcher.pillOn
        property real cardOn: win.launcher.cardMask
        property real selOn: win.launcher.selOn
        property real blend: win.launcher.blend
        property real fallN: win.launcher.fallCount
        property real bodyLevel: win.launcher.bodyLevel
        property real selLevel: win.launcher.selLevel
    }
}
