pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    PwObjectTracker { objects: [ Pipewire.defaultAudioSink ] }

    property int volumeValue: Math.round((Pipewire.defaultAudioSink?.audio?.volume ?? 0) * 100)
    property bool volumeMuted: Pipewire.defaultAudioSink?.audio?.muted ?? false
    property string volumeIcon: iconFor(volumeValue, volumeMuted)
    property string volumeText: volumeIcon + " " + volumeValue + "%"

    function iconFor(value, muted) {
        if (muted) return "\ueee8"
        if (value === 0) return "\uf026"
        if (value < 50) return "\uf027"
        return "\uf028"
    }

    Process {
        id: volumeUpProcess
        command: ["wpctl", "set-volume", "-l", "1", "@DEFAULT_AUDIO_SINK@", "1%+"]
    }

    Process {
        id: volumeDownProcess
        command: ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "1%-"]
    }

    Process {
        id: volumeMuteProcess
        command: ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]
    }

    function volumeUp() {
        volumeUpProcess.running = true
    }

    function volumeDown() {
        volumeDownProcess.running = true
    }

    function volumeMute() {
        volumeMuteProcess.running = true
    }

}
