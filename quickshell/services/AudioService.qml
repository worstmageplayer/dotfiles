pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property string eqSinkName: "effect_input.eq10"
    readonly property string eqPlaybackName: "effect_output.eq10"

    readonly property PwNode defaultSink: Pipewire.defaultAudioSink
    readonly property PwNode defaultSource: Pipewire.defaultAudioSource
    readonly property PwNode eqSink: Pipewire.nodes.values.find(n => n.name === eqSinkName) || null
    readonly property PwNode eqPlayback: Pipewire.nodes.values.find(n => n.name === eqPlaybackName) || null
    readonly property bool eqActive: eqSink !== null && defaultSink !== null && defaultSink.id === eqSink.id

    readonly property var sinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream && n.name !== eqSinkName)
    readonly property var sources: Pipewire.nodes.values.filter(n => n.audio && !n.isSink && !n.isStream)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isSink && n.isStream && n.name !== eqPlaybackName)

    property PwNode lastEqTarget: null
    property PwNode pendingHwRaise: null

    property string activePort: ""
    property string activePortLabel: ""
    property bool portReady: false
    property bool pendingPortQuery: false
    property bool volStateLoaded: false
    property var routeVolumes: ({})
    property string currentVolumeRoute: ""
    property bool restoringVolume: false
    property string pendingRouteTarget: ""
    property string _portStdout: ""
    property bool _portExited: false
    property bool _portStdoutDone: false
    property int _portExitCode: -1

    readonly property PwNode linkedEqTarget: {
        if (!eqPlayback)
            return null;
        for (const group of eqLinkTracker.linkGroups) {
            const target = group?.target;
            if (target && target.isSink && !target.isStream && target.name !== eqSinkName)
                return target;
        }
        return null;
    }

    readonly property PwNode activeOutputSink: {
        if (!eqActive)
            return defaultSink;
        if (linkedEqTarget)
            return linkedEqTarget;
        if (lastEqTarget && sinks.some(s => s.id === lastEqTarget.id))
            return lastEqTarget;
        return sinks.length > 0 ? sinks[0] : defaultSink;
    }

    readonly property string activeRouteKey: {
        if (!activeOutputSink || !activeOutputSink.name)
            return "";
        return activePort.length > 0 ? activeOutputSink.name + ":" + activePort : activeOutputSink.name;
    }

    readonly property string activeRouteLabel: {
        const base = deviceLabel(activeOutputSink);
        if (!base)
            return "";
        if (activePortLabel.length > 0 && base.toLowerCase().indexOf(activePortLabel.toLowerCase()) === -1)
            return base + " · " + activePortLabel;
        return base;
    }

    readonly property real volume: defaultSink?.audio && !isNaN(defaultSink.audio.volume) ? defaultSink.audio.volume : 0
    readonly property int volumePercent: Math.round(volume * 100)
    readonly property bool muted: Boolean(defaultSink?.audio?.muted)

    Component.onCompleted: portQueryTimer.restart()

    onLinkedEqTargetChanged: {
        if (linkedEqTarget)
            lastEqTarget = linkedEqTarget;
    }

    onEqActiveChanged: normalizeTimer.restart()

    onActiveOutputSinkChanged: {
        portReady = false;
        activePort = "";
        activePortLabel = "";
        hwRaiseTimer.stop();
        pendingHwRaise = null;
        portQueryTimer.restart();
        normalizeTimer.restart();
    }

    onActiveRouteKeyChanged: handleRouteSwitch()

    onVolumeChanged: recordCurrentVolume()
    onMutedChanged: recordCurrentVolume()

    function recordCurrentVolume() {
        if (!eqActive || !volStateLoaded || !portReady || restoringVolume || hwRaiseTimer.running)
            return;
        if (!currentVolumeRoute || currentVolumeRoute !== activeRouteKey)
            return;
        if (!eqSink?.audio || isNaN(eqSink.audio.volume))
            return;
        const copy = Object.assign({}, routeVolumes);
        copy[currentVolumeRoute] = {
            volume: Math.max(0, Math.min(1, eqSink.audio.volume)),
            muted: Boolean(eqSink.audio.muted)
        };
        routeVolumes = copy;
        volSaveTimer.restart();
    }

    function handleRouteSwitch() {
        if (!volStateLoaded || !portReady || !activeRouteKey)
            return;
        if (activeRouteKey === currentVolumeRoute)
            return;

        if (currentVolumeRoute && eqActive && eqSink?.audio && !isNaN(eqSink.audio.volume)) {
            const copy = Object.assign({}, routeVolumes);
            copy[currentVolumeRoute] = {
                volume: Math.max(0, Math.min(1, eqSink.audio.volume)),
                muted: Boolean(eqSink.audio.muted)
            };
            routeVolumes = copy;
            volSaveTimer.restart();
        }

        currentVolumeRoute = activeRouteKey;

        if (!eqActive || !eqSink?.audio)
            return;

        const saved = routeVolumes[activeRouteKey];
        if (saved && typeof saved.volume === "number" && !isNaN(saved.volume)) {
            normalizeTimer.stop();
            restoringVolume = true;
            restoreGuardTimer.restart();
            eqSink.audio.volume = Math.max(0, Math.min(1, saved.volume));
            eqSink.audio.muted = Boolean(saved.muted);
            ensureHardwareUnity();
        } else {
            normalizeTimer.restart();
        }
    }

    function ensureHardwareUnity() {
        if (!eqActive || !activeOutputSink?.audio || activeOutputSink.id === eqSink?.id)
            return;
        if (eqPlayback?.audio) {
            if (eqPlayback.audio.muted)
                eqPlayback.audio.muted = false;
            if (!isNaN(eqPlayback.audio.volume) && eqPlayback.audio.volume < 0.99)
                eqPlayback.audio.volume = 1.0;
        }
        if (activeOutputSink.audio.muted)
            activeOutputSink.audio.muted = false;
        if (!isNaN(activeOutputSink.audio.volume) && activeOutputSink.audio.volume < 0.99) {
            pendingHwRaise = activeOutputSink;
            hwRaiseTimer.restart();
        }
    }

    function normalizeHardwareSink() {
        if (!eqActive || !portReady || hwRaiseTimer.running || !eqSink?.audio || !activeOutputSink?.audio)
            return;
        if (activeOutputSink.id === eqSink.id)
            return;

        if (eqPlayback?.audio) {
            if (eqPlayback.audio.muted)
                eqPlayback.audio.muted = false;
            if (!isNaN(eqPlayback.audio.volume) && eqPlayback.audio.volume < 0.99)
                eqPlayback.audio.volume = 1.0;
        }

        const hw = activeOutputSink;
        const hwVol = hw.audio.volume;
        const eqVol = eqSink.audio.volume;
        if (isNaN(hwVol) || isNaN(eqVol))
            return;

        const needsVol = hwVol < 0.99;
        const needsUnmute = Boolean(hw.audio.muted);
        if (!needsVol && !needsUnmute)
            return;

        if (needsUnmute) {
            eqSink.audio.muted = true;
            hw.audio.muted = false;
        }
        if (needsVol) {
            const combined = Math.max(0, Math.min(1, eqVol * hwVol));
            restoringVolume = true;
            restoreGuardTimer.restart();
            eqSink.audio.volume = combined;
            pendingHwRaise = hw;
            hwRaiseTimer.restart();
        }
    }

    function queryActivePort() {
        if (!activeOutputSink || !activeOutputSink.name) {
            activePort = "";
            activePortLabel = "";
            portReady = true;
            return;
        }
        if (portQueryProc.running) {
            pendingPortQuery = true;
            return;
        }
        _portStdout = "";
        _portExited = false;
        _portStdoutDone = false;
        _portExitCode = -1;
        portQueryProc.running = true;
    }

    function _finalizePortQuery() {
        if (!_portExited || !_portStdoutDone)
            return;
        if (pendingPortQuery) {
            pendingPortQuery = false;
            queryActivePort();
            return;
        }
        if (_portExitCode !== 0) {
            portRetryTimer.restart();
            return;
        }

        const targetName = activeOutputSink?.name || "";
        if (!targetName) {
            activePort = "";
            activePortLabel = "";
            portReady = true;
            return;
        }

        let foundPort = "";
        let foundLabel = "";
        const blocks = _portStdout.split(/^Sink #\d+/m);
        for (const block of blocks) {
            const nameMatch = block.match(/^\s*Name:\s*(.+)$/m);
            if (!nameMatch || nameMatch[1].trim() !== targetName)
                continue;

            const activeMatch = block.match(/^\s*Active Port:\s*(.+)$/m);
            if (activeMatch) {
                foundPort = activeMatch[1].trim();
                const portLines = block.split("\n");
                let inPorts = false;
                for (const line of portLines) {
                    if (/^\s*Ports:\s*$/.test(line)) {
                        inPorts = true;
                        continue;
                    }
                    if (inPorts) {
                        if (/^\s*Active Port:/.test(line) || !/^\t\t/.test(line))
                            break;
                        const trimmed = line.trim();
                        if (trimmed.startsWith(foundPort + ":")) {
                            const rest = trimmed.slice(foundPort.length + 1).trim();
                            foundLabel = rest.replace(/\s*\(.*$/, "").trim();
                            break;
                        }
                    }
                }
            }
            break;
        }

        const changed = foundPort !== activePort;
        activePort = foundPort;
        activePortLabel = foundLabel;
        portReady = true;
        if (changed || !currentVolumeRoute)
            handleRouteSwitch();
    }

    Timer {
        id: restoreGuardTimer
        interval: 120
        repeat: false
        onTriggered: root.restoringVolume = false
    }

    Timer {
        id: portRetryTimer
        interval: 500
        repeat: false
        onTriggered: root.queryActivePort()
    }

    Timer {
        id: portQueryTimer
        interval: 80
        repeat: false
        onTriggered: root.queryActivePort()
    }

    Timer {
        id: subscribeRestartTimer
        interval: 1500
        repeat: false
        onTriggered: {
            pactlSubscribe.running = true;
            portQueryTimer.restart();
        }
    }

    Timer {
        id: normalizeTimer
        interval: 150
        repeat: false
        onTriggered: root.normalizeHardwareSink()
    }

    Timer {
        id: hwRaiseTimer
        interval: 50
        repeat: false
        onTriggered: {
            const hw = root.pendingHwRaise;
            root.pendingHwRaise = null;
            if (hw?.audio && root.eqActive)
                hw.audio.volume = 1.0;
            root.recordCurrentVolume();
        }
    }

    Timer {
        id: volSaveTimer
        interval: 250
        repeat: false
        onTriggered: volStateFile.setText(JSON.stringify(root.routeVolumes, null, 2))
    }

    Process {
        id: pactlSubscribe
        running: true
        environment: ({ LC_ALL: "C" })
        command: ["pactl", "subscribe"]
        stdout: SplitParser {
            onRead: line => {
                if (line.indexOf("on card #") !== -1) {
                    portQueryTimer.restart();
                    return;
                }
                if (line.indexOf("on sink #") !== -1) {
                    if (root.eqSink && line.indexOf("on sink #" + root.eqSink.id) !== -1)
                        return;
                    portQueryTimer.restart();
                }
            }
        }
        onExited: subscribeRestartTimer.restart()
    }

    Process {
        id: portQueryProc
        environment: ({ LC_ALL: "C" })
        command: ["pactl", "list", "sinks"]
        stdout: StdioCollector {
            onStreamFinished: {
                root._portStdout = this.text;
                root._portStdoutDone = true;
                root._finalizePortQuery();
            }
        }
        onExited: exitCode => {
            root._portExitCode = exitCode;
            root._portExited = true;
            root._finalizePortQuery();
        }
    }

    FileView {
        id: volStateFile
        path: Quickshell.statePath("audio-volumes.json")
        atomicWrites: true
        printErrors: false

        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                root.routeVolumes = parsed && typeof parsed === "object" && !Array.isArray(parsed) ? parsed : {};
            } catch (e) {
                root.routeVolumes = {};
            }
            root.volStateLoaded = true;
            if (root.portReady && root.activeRouteKey)
                root.handleRouteSwitch();
        }

        onLoadFailed: {
            root.routeVolumes = {};
            root.volStateLoaded = true;
            if (root.portReady && root.activeRouteKey)
                root.currentVolumeRoute = root.activeRouteKey;
        }
    }

    Connections {
        target: root.activeOutputSink
        function onReadyChanged() {
            if (root.activeOutputSink?.ready) {
                portQueryTimer.restart();
                normalizeTimer.restart();
            }
        }
    }

    Connections {
        target: root.eqSink
        function onReadyChanged() {
            if (root.eqSink?.ready)
                normalizeTimer.restart();
        }
    }

    PwNodeLinkTracker {
        id: eqLinkTracker
        node: root.eqPlayback
    }

    PwObjectTracker {
        objects: [root.defaultSink, root.defaultSource, root.eqSink, root.eqPlayback]
            .concat(root.sinks.filter(s => s !== root.defaultSink))
            .concat(root.sources.filter(s => s !== root.defaultSource))
            .concat(root.streams)
            .filter(o => o)
    }

    Process {
        id: routeProc
        onExited: {
            if (root.pendingRouteTarget && root.eqPlayback) {
                const next = root.pendingRouteTarget;
                root.pendingRouteTarget = "";
                routeProc.command = ["pw-metadata", "0", String(root.eqPlayback.id), "target.object", next];
                routeProc.running = true;
            }
        }
    }

    function setVolume(node, value) {
        if (!node || !node.audio)
            return;
        node.audio.volume = Math.max(0, Math.min(1, value));
    }

    function stepVolume(node, steps) {
        const audio = node?.audio;
        if (!audio || isNaN(audio.volume))
            return;
        const next = (Math.round(audio.volume * 100) + steps) / 100;
        audio.volume = steps > 0 ? Math.max(0, Math.min(1, next)) : Math.max(0, next);
    }

    function toggleMute(node) {
        if (!node || !node.audio)
            return;
        node.audio.muted = !node.audio.muted;
    }

    function setDefaultSink(node) {
        if (!node)
            return;
        if (eqSink && eqPlayback) {
            if (defaultSink?.id !== eqSink.id)
                Pipewire.preferredDefaultAudioSink = eqSink;
            lastEqTarget = node;
            const target = node.properties?.["object.serial"] || node.name;
            if (target) {
                if (routeProc.running) {
                    pendingRouteTarget = String(target);
                } else {
                    pendingRouteTarget = "";
                    routeProc.command = ["pw-metadata", "0", String(eqPlayback.id), "target.object", String(target)];
                    routeProc.running = true;
                }
            }
            return;
        }
        if (defaultSink?.id !== node.id)
            Pipewire.preferredDefaultAudioSink = node;
    }

    function setDefaultSource(node) {
        if (node && defaultSource?.id !== node.id)
            Pipewire.preferredDefaultAudioSource = node;
    }

    function deviceLabel(node) {
        if (!node)
            return "";
        return node.description || node.nickname || node.name || "";
    }

    function streamLabel(node) {
        if (!node)
            return "";
        const props = node.properties || {};
        return props["application.name"] || node.description || node.nickname || node.name || "";
    }
}
