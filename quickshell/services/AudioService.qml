pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode defaultSink: Pipewire.defaultAudioSink
    readonly property PwNode defaultSource: Pipewire.defaultAudioSource
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var sources: Pipewire.nodes.values.filter(n => n.audio && !n.isSink && !n.isStream)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isSink && n.isStream)

    readonly property real volume: defaultSink?.audio && !isNaN(defaultSink.audio.volume) ? defaultSink.audio.volume : 0
    readonly property int volumePercent: Math.round(volume * 100)
    readonly property bool muted: Boolean(defaultSink?.audio?.muted)

    PwObjectTracker {
        objects: [root.defaultSink, root.defaultSource]
            .concat(root.sinks.filter(s => s !== root.defaultSink))
            .concat(root.sources.filter(s => s !== root.defaultSource))
            .concat(root.streams)
            .filter(o => o)
    }

    function setVolume(node, value) {
        if (!node || !node.audio)
            return;
        node.audio.volume = Math.max(0, Math.min(1, value));
    }

    function stepVolume(deltaPercent) {
        const audio = defaultSink?.audio;
        if (!audio || isNaN(audio.volume))
            return;
        const next = (Math.round(audio.volume * 100) + deltaPercent) / 100;
        audio.volume = deltaPercent > 0 ? Math.max(0, Math.min(1, next)) : Math.max(0, next);
    }

    function toggleMute(node) {
        if (!node || !node.audio)
            return;
        node.audio.muted = !node.audio.muted;
    }

    function setDefaultSink(node) {
        if (node && defaultSink?.id !== node.id)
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
