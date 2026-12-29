pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property var bandLabels: ["31", "62", "125", "250", "500", "1k", "2k", "4k", "8k", "16k"]
    readonly property real minGain: -12
    readonly property real maxGain: 12

    readonly property var builtinPresets: [
        { name: "Flat", gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
        { name: "Bass Boost", gains: [5, 4.5, 3, 1, 0, 0, 0, 0, 0.5, 1] },
        { name: "Warm", gains: [2.5, 3, 2, 1, 0, -0.5, -1, -1.5, -2, -2] },
        { name: "Vocal", gains: [-2, -1.5, -0.5, 1, 3, 3.5, 2.5, 1, 0, -1] },
        { name: "V-Shape", gains: [4, 3, 1.5, -1, -2, -1.5, 0.5, 2, 3.5, 4] },
        { name: "Treble", gains: [-1, -0.5, 0, 0, 0.5, 1, 2, 3.5, 4.5, 5] }
    ]

    readonly property var bandFreqs: [31.25, 62.5, 125, 250, 500, 1000, 2000, 4000, 8000, 16000]
    readonly property var bandQs: [0.707, 1.414, 1.414, 1.414, 1.414, 1.414, 1.414, 1.414, 1.414, 0.707]
    readonly property bool available: AudioService.eqSink !== null
    readonly property string activeDeviceKey: AudioService.portReady ? AudioService.activeRouteKey : ""
    readonly property string activeDeviceLabel: AudioService.activeRouteLabel

    property bool stateLoaded: false
    property bool enabled: true
    property string activePreset: "Flat"
    property var gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    property var customPresets: ({})
    property var deviceProfiles: ({})
    property bool pendingApply: false

    readonly property real preampDb: {
        if (!enabled)
            return 0;
        const fs = 48000;
        const coeffs = [];
        for (let i = 0; i < 10; i++) {
            const g = gains[i] || 0;
            if (Math.abs(g) < 0.01)
                continue;
            const A = Math.pow(10, g / 40);
            const w0 = 2 * Math.PI * bandFreqs[i] / fs;
            const cw = Math.cos(w0);
            const sw = Math.sin(w0);
            const alpha = sw / (2 * bandQs[i]);
            let b0, b1, b2, a0, a1, a2;
            if (i === 0) {
                const t = 2 * Math.sqrt(A) * alpha;
                b0 = A * ((A + 1) - (A - 1) * cw + t);
                b1 = 2 * A * ((A - 1) - (A + 1) * cw);
                b2 = A * ((A + 1) - (A - 1) * cw - t);
                a0 = (A + 1) + (A - 1) * cw + t;
                a1 = -2 * ((A - 1) + (A + 1) * cw);
                a2 = (A + 1) + (A - 1) * cw - t;
            } else if (i === 9) {
                const t = 2 * Math.sqrt(A) * alpha;
                b0 = A * ((A + 1) + (A - 1) * cw + t);
                b1 = -2 * A * ((A - 1) + (A + 1) * cw);
                b2 = A * ((A + 1) + (A - 1) * cw - t);
                a0 = (A + 1) - (A - 1) * cw + t;
                a1 = 2 * ((A - 1) - (A + 1) * cw);
                a2 = (A + 1) - (A - 1) * cw - t;
            } else {
                b0 = 1 + alpha * A;
                b1 = -2 * cw;
                b2 = 1 - alpha * A;
                a0 = 1 + alpha / A;
                a1 = -2 * cw;
                a2 = 1 - alpha / A;
            }
            coeffs.push([b0 / a0, b1 / a0, b2 / a0, a1 / a0, a2 / a0]);
        }
        if (coeffs.length === 0)
            return 0;
        let peak = 0;
        const steps = 48;
        for (let k = 0; k <= steps; k++) {
            const f = 20 * Math.pow(1000, k / steps);
            const w = 2 * Math.PI * f / fs;
            const c1 = Math.cos(w), s1 = Math.sin(w);
            const c2 = Math.cos(2 * w), s2 = Math.sin(2 * w);
            let db = 0;
            for (let j = 0; j < coeffs.length; j++) {
                const c = coeffs[j];
                const nr = c[0] + c[1] * c1 + c[2] * c2;
                const ni = -(c[1] * s1 + c[2] * s2);
                const dr = 1 + c[3] * c1 + c[4] * c2;
                const di = -(c[3] * s1 + c[4] * s2);
                db += 10 * Math.log10((nr * nr + ni * ni) / (dr * dr + di * di));
            }
            if (db > peak)
                peak = db;
        }
        return -Math.ceil(peak * 10) / 10;
    }

    readonly property var allPresets: {
        const list = [];
        for (const p of builtinPresets)
            list.push({ name: p.name, gains: p.gains, custom: false });
        const names = Object.keys(customPresets).sort((a, b) => a.localeCompare(b));
        for (const name of names)
            list.push({ name: name, gains: customPresets[name], custom: true });
        return list;
    }

    readonly property bool isFlat: {
        for (let i = 0; i < gains.length; i++) {
            if (Math.abs(gains[i]) > 0.05)
                return false;
        }
        return true;
    }

    function clampGain(v) {
        const clamped = Math.max(minGain, Math.min(maxGain, Number(v) || 0));
        return Math.round(clamped * 2) / 2;
    }

    function normalizeGains(arr) {
        const out = [];
        for (let i = 0; i < 10; i++)
            out.push(Array.isArray(arr) && i < arr.length ? clampGain(arr[i]) : 0);
        return out;
    }

    function gainsEqual(a, b) {
        if (!Array.isArray(a) || !Array.isArray(b) || a.length !== 10 || b.length !== 10)
            return false;
        for (let i = 0; i < 10; i++) {
            if (Math.abs(a[i] - b[i]) > 0.05)
                return false;
        }
        return true;
    }

    function detectPresetName(arr) {
        for (const p of allPresets) {
            if (gainsEqual(arr, p.gains))
                return p.name;
        }
        return "Custom";
    }

    function commitDeviceProfile() {
        if (!activeDeviceKey)
            return;
        const copy = Object.assign({}, deviceProfiles);
        copy[activeDeviceKey] = {
            enabled: enabled,
            preset: activePreset,
            gains: gains.slice()
        };
        deviceProfiles = copy;
        saveTimer.restart();
    }

    function loadProfileForDevice(key) {
        const prof = key && deviceProfiles[key] ? deviceProfiles[key] : null;
        if (prof) {
            enabled = prof.enabled !== false;
            gains = normalizeGains(prof.gains);
            activePreset = detectPresetName(gains);
        } else {
            enabled = true;
            gains = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
            activePreset = "Flat";
        }
        applyNow();
    }

    function toggleEnabled() {
        enabled = !enabled;
        commitDeviceProfile();
        applyNow();
    }

    function setBand(index, value) {
        if (index < 0 || index >= 10)
            return;
        const nextVal = clampGain(value);
        if (Math.abs(gains[index] - nextVal) < 0.01)
            return;
        const next = gains.slice();
        next[index] = nextVal;
        gains = next;
        activePreset = detectPresetName(next);
        commitDeviceProfile();
        scheduleApply();
    }

    function stepBand(index, steps) {
        if (index < 0 || index >= 10 || steps === 0)
            return;
        setBand(index, gains[index] + steps * 0.5);
    }

    function applyPreset(name) {
        const found = allPresets.find(p => p.name === name);
        if (!found)
            return;
        gains = normalizeGains(found.gains);
        activePreset = found.name;
        if (!enabled)
            enabled = true;
        commitDeviceProfile();
        applyNow();
    }

    function resetFlat() {
        gains = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
        activePreset = "Flat";
        commitDeviceProfile();
        applyNow();
    }

    function saveCustomPreset(rawName) {
        const name = (rawName || "").trim();
        if (name.length === 0)
            return false;
        if (builtinPresets.some(p => p.name.toLowerCase() === name.toLowerCase()))
            return false;
        const copy = Object.assign({}, customPresets);
        copy[name] = gains.slice();
        customPresets = copy;
        activePreset = name;
        commitDeviceProfile();
        saveTimer.restart();
        return true;
    }

    function deleteCustomPreset(name) {
        if (!customPresets[name])
            return;
        const copy = Object.assign({}, customPresets);
        delete copy[name];
        customPresets = copy;
        if (activePreset === name)
            activePreset = detectPresetName(gains);
        commitDeviceProfile();
        saveTimer.restart();
    }

    function scheduleApply() {
        if (!available)
            return;
        if (!applyTimer.running)
            applyTimer.start();
    }

    function applyNow() {
        applyTimer.stop();
        runApply();
    }

    function runApply() {
        const node = AudioService.eqSink;
        if (!node)
            return;
        if (applyProc.running) {
            pendingApply = true;
            return;
        }
        const preampLinear = enabled ? Math.pow(10, preampDb / 20) : 1.0;
        const parts = ['"eq_preamp:Gain 1"', preampLinear.toFixed(4)];
        for (let i = 0; i < 10; i++) {
            const g = enabled ? gains[i] : 0;
            parts.push('"eq_band_' + (i + 1) + ':Gain"', g.toFixed(2));
        }
        const payload = "{ params = [ " + parts.join(" ") + " ] }";
        applyProc.command = ["pw-cli", "s", String(node.id), "Props", payload];
        applyProc.running = true;
    }

    function persistState() {
        const data = {
            presets: customPresets,
            devices: deviceProfiles
        };
        stateFile.setText(JSON.stringify(data, null, 2));
    }

    onActiveDeviceKeyChanged: {
        if (stateLoaded && activeDeviceKey.length > 0)
            loadProfileForDevice(activeDeviceKey);
    }

    Connections {
        target: AudioService
        function onEqSinkChanged() {
            if (AudioService.eqSink && root.stateLoaded)
                root.applyNow();
        }
    }

    Timer {
        id: applyTimer
        interval: 30
        repeat: false
        onTriggered: root.runApply()
    }

    Timer {
        id: saveTimer
        interval: 250
        repeat: false
        onTriggered: root.persistState()
    }

    Process {
        id: applyProc
        onExited: exitCode => {
            if (exitCode !== 0)
                console.warn("EqService: pw-cli exited with code", exitCode);
            if (root.pendingApply) {
                root.pendingApply = false;
                root.runApply();
            }
        }
    }

    FileView {
        id: stateFile
        path: Quickshell.statePath("eq-state.json")
        atomicWrites: true
        printErrors: false

        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                if (parsed && typeof parsed === "object") {
                    const loadedPresets = {};
                    if (parsed.presets && typeof parsed.presets === "object") {
                        for (const k of Object.keys(parsed.presets))
                            loadedPresets[k] = root.normalizeGains(parsed.presets[k]);
                    }
                    root.customPresets = loadedPresets;
                    root.deviceProfiles = parsed.devices && typeof parsed.devices === "object" ? parsed.devices : {};
                }
            } catch (e) {
                root.customPresets = {};
                root.deviceProfiles = {};
            }
            root.stateLoaded = true;
            if (root.activeDeviceKey.length > 0)
                root.loadProfileForDevice(root.activeDeviceKey);
            else if (root.available)
                root.applyNow();
        }

        onLoadFailed: {
            root.customPresets = {};
            root.deviceProfiles = {};
            root.stateLoaded = true;
            if (root.available)
                root.applyNow();
        }
    }
}
