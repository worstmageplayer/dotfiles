pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    PwObjectTracker { objects: [ Pipewire.defaultAudioSink ] }

    property int volumeValue: Math.round((Pipewire.defaultAudioSink?.audio?.volume ?? 0) * 100)
    property bool volumeMuted: Pipewire.defaultAudioSink?.audio?.muted ?? false

    function stepVolume(delta) {
        const audio = Pipewire.defaultAudioSink?.audio
        if (!audio || isNaN(audio.volume))
            return
        const next = (Math.round(audio.volume * 100) + delta) / 100
        audio.volume = delta > 0 ? Math.max(0, Math.min(1, next)) : Math.max(0, next)
    }

    function volumeUp() {
        stepVolume(1)
    }

    function volumeDown() {
        stepVolume(-1)
    }
}
