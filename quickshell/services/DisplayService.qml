pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string monitorName: ""
    property int width: 0
    property int height: 0
    property int refreshRate: 0
    property real scale: 1
    property int posX: 0
    property int posY: 0
    property var availableRates: []
    readonly property var scalePresets: [1, 1.333333, 1.666667, 2]
    property string renderGpu: ""
    property string dgpuName: ""
    property string dgpuStatus: ""
    property bool busy: false
    property bool _refreshQueued: false
    property bool _waitingPostApplyRefresh: false
    property bool _applyExited: false
    property bool _applyStdoutDone: false
    property int _applyExitCode: -1
    property string _applyStdout: ""
    property string _pendingMode: ""
    property string _pendingScale: ""
    property bool _pendingSave: false
    property bool _saveQueued: false
    property string _queuedSaveMode: ""
    property string _queuedSaveScale: ""

    readonly property string resolutionText: width > 0 && height > 0 ? width + " × " + height : ""
    readonly property bool dgpuActive: dgpuStatus === "active"

    Component.onCompleted: refresh()

    function _formatGpuName(driver, pciName) {
        let vendor = "";
        if (driver === "i915" || driver === "xe")
            vendor = "Intel";
        else if (driver === "nvidia")
            vendor = "NVIDIA";
        else if (driver === "amdgpu")
            vendor = "AMD";

        let model = pciName || "";
        const bracket = model.match(/\[([^\]]+)\]/);
        if (bracket)
            model = bracket[1];
        model = model
            .replace(/\s+Max-Q\s*\/\s*Mobile/i, "")
            .replace(/\s+Mobile/i, "")
            .replace(/\s+Graphics$/i, "")
            .replace(/^GeForce\s+/i, "")
            .trim();

        if (vendor && model) {
            if (model.toLowerCase().startsWith(vendor.toLowerCase()))
                return model;
            return vendor + " " + model;
        }
        return model || vendor || driver || "";
    }

    function _parseMonitorJson(jsonText) {
        let monitors = [];
        try {
            monitors = JSON.parse(jsonText);
        } catch (e) {
            return;
        }
        if (!Array.isArray(monitors) || monitors.length === 0)
            return;
        const mon = monitors.find(m => m.focused) || monitors[0];
        if (!mon)
            return;

        root.monitorName = mon.name || "";
        root.width = mon.width || 0;
        root.height = mon.height || 0;
        root.refreshRate = mon.refreshRate ? Math.round(mon.refreshRate) : 0;
        root.scale = mon.scale || 1;
        root.posX = mon.x || 0;
        root.posY = mon.y || 0;

        const targetPrefix = root.width + "x" + root.height + "@";
        const rateSet = {};
        const rates = [];
        const modes = Array.isArray(mon.availableModes) ? mon.availableModes : [];
        for (let i = 0; i < modes.length; i++) {
            const mode = String(modes[i]);
            if (!mode.startsWith(targetPrefix))
                continue;
            const hz = Math.round(parseFloat(mode.slice(targetPrefix.length)));
            if (!isNaN(hz) && hz > 0 && !rateSet[hz]) {
                rateSet[hz] = true;
                rates.push(hz);
            }
        }
        rates.sort((a, b) => a - b);
        root.availableRates = rates;
    }

    function _parseSysfsSection(sysfsText) {
        const lines = sysfsText.trim().split("\n");
        const connGpus = {};
        let firstConnGpu = "";
        let dgpu = "";
        let dgpuSt = "";

        for (let i = 0; i < lines.length; i++) {
            const line = lines[i].trim();
            if (!line)
                continue;
            const parts = line.split("\t");
            if (parts[0] === "CONN") {
                const connName = parts[1] || "";
                const gpuName = _formatGpuName(parts[2] || "", parts[3] || "");
                if (connName && gpuName) {
                    connGpus[connName] = gpuName;
                    if (!firstConnGpu)
                        firstConnGpu = gpuName;
                }
            } else if (parts[0] === "DGPU") {
                dgpu = _formatGpuName(parts[1] || "", parts[2] || "");
                dgpuSt = (parts[3] || "").trim();
            }
        }

        const matched = root.monitorName && connGpus[root.monitorName] ? connGpus[root.monitorName] : firstConnGpu;
        if (matched)
            root.renderGpu = matched;
        root.dgpuName = dgpu;
        root.dgpuStatus = dgpuSt;
    }

    function refresh() {
        if (infoProc.running) {
            _refreshQueued = true;
            return;
        }
        infoProc.running = true;
    }

    function _runSave(modeArg, scaleArg) {
        if (saveProc.running) {
            _saveQueued = true;
            _queuedSaveMode = modeArg;
            _queuedSaveScale = scaleArg;
            return;
        }
        saveProc.command = [
            "sh", "-c",
            'dir="$HOME/.local/state/quickshell"; mkdir -p "$dir" && printf \'return { mode = "%s", scale = "%s" }\\n\' "$1" "$2" > "$dir/display.lua.tmp" && mv -f "$dir/display.lua.tmp" "$dir/display.lua"',
            "--",
            modeArg,
            scaleArg
        ];
        saveProc.running = true;
    }

    function _finalizeApply() {
        if (!_applyExited || !_applyStdoutDone)
            return;
        const ok = _applyExitCode === 0 && _applyStdout.trim() === "ok";
        if (ok && _pendingSave)
            _runSave(_pendingMode, _pendingScale);
        _waitingPostApplyRefresh = true;
        refresh();
    }

    function _applyMonitor(hz, newScale) {
        if (!monitorName || !(width > 0) || !(height > 0) || !(hz > 0) || !(newScale > 0) || busy)
            return;
        busy = true;
        _applyExited = false;
        _applyStdoutDone = false;
        _applyExitCode = -1;
        _applyStdout = "";
        const safeOut = monitorName.replace(/[\r\n\\"]/g, "");
        const modeArg = width + "x" + height + "@" + hz;
        const scaleArg = String(Number(newScale.toFixed(6)));
        _pendingMode = modeArg;
        _pendingScale = scaleArg;
        _pendingSave = safeOut.startsWith("eDP-");
        const lua = 'hl.monitor({ output = "' + safeOut + '", mode = "' + modeArg + '", position = "' + posX + "x" + posY + '", scale = "' + scaleArg + '" })';
        applyProc.command = ["hyprctl", "eval", lua];
        applyProc.running = true;
    }

    function setRefreshRate(hz) {
        if (hz === refreshRate)
            return;
        _applyMonitor(hz, scale);
    }

    function setScale(newScale) {
        if (Math.abs(newScale - scale) < 0.02)
            return;
        _applyMonitor(refreshRate, newScale);
    }

    // Passive sysfs + /usr/share/hwdata/pci.ids probe (avoids lspci / nvidia-smi so a suspended dGPU stays asleep).
    Process {
        id: infoProc
        command: [
            "sh", "-c",
            "hyprctl monitors -j 2>/dev/null || echo '[]'\n" +
            "echo '===SYSFS==='\n" +
            "lookup_pci() {\n" +
            "  v=$(printf '%s' \"$1\" | tr 'A-F' 'a-f')\n" +
            "  d=$(printf '%s' \"$2\" | tr 'A-F' 'a-f')\n" +
            "  awk -v v=\"$v\" -v d=\"$d\" '$0 ~ \"^\" v \" \" {m=1; next} /^[0-9a-f]{4} / {m=0} m && $0 ~ \"^\\t\" d \" \" {sub(/^\\t[0-9a-f]{4}[[:space:]]+/, \"\"); print; exit}' /usr/share/hwdata/pci.ids 2>/dev/null\n" +
            "}\n" +
            "for c in /sys/class/drm/card[0-9]*; do\n" +
            "  case \"$(basename \"$c\")\" in *-*) continue;; esac\n" +
            "  ue=\"$c/device/uevent\"\n" +
            "  [ -r \"$ue\" ] || continue\n" +
            "  drv=$(awk -F= '$1==\"DRIVER\"{print $2}' \"$ue\")\n" +
            "  pid=$(awk -F= '$1==\"PCI_ID\"{print $2}' \"$ue\")\n" +
            "  ven=${pid%%:*}\n" +
            "  dev=${pid#*:}\n" +
            "  name=$(lookup_pci \"$ven\" \"$dev\")\n" +
            "  cname=$(basename \"$c\")\n" +
            "  for st in /sys/class/drm/\"$cname\"-*/status; do\n" +
            "    [ -r \"$st\" ] || continue\n" +
            "    if [ \"$(cat \"$st\")\" = 'connected' ]; then\n" +
            "      base=${st#/sys/class/drm/\"$cname\"-}\n" +
            "      conn=${base%/status}\n" +
            "      printf 'CONN\\t%s\\t%s\\t%s\\n' \"$conn\" \"$drv\" \"$name\"\n" +
            "    fi\n" +
            "  done\n" +
            "  if [ \"$drv\" = 'nvidia' ]; then\n" +
            "    rs=$(cat \"$c/device/power/runtime_status\" 2>/dev/null)\n" +
            "    printf 'DGPU\\t%s\\t%s\\t%s\\n' \"$drv\" \"$name\" \"$rs\"\n" +
            "  fi\n" +
            "done"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const sep = "===SYSFS===";
                const idx = this.text.indexOf(sep);
                if (idx >= 0) {
                    root._parseMonitorJson(this.text.slice(0, idx));
                    root._parseSysfsSection(this.text.slice(idx + sep.length));
                } else {
                    root._parseMonitorJson(this.text);
                }
            }
        }
        onExited: {
            if (root._refreshQueued) {
                root._refreshQueued = false;
                infoProc.running = true;
                return;
            }
            if (root._waitingPostApplyRefresh) {
                root._waitingPostApplyRefresh = false;
                root.busy = false;
            }
        }
    }

    Process {
        id: applyProc
        stdout: StdioCollector {
            id: applyOut
            onStreamFinished: {
                root._applyStdout = this.text;
                root._applyStdoutDone = true;
                root._finalizeApply();
            }
        }
        onExited: exitCode => {
            root._applyExitCode = exitCode;
            root._applyExited = true;
            root._finalizeApply();
        }
        onRunningChanged: {
            if (!running && !root._applyExited && root.busy)
                root.busy = false;
        }
    }

    Process {
        id: saveProc
        onExited: {
            if (root._saveQueued) {
                root._saveQueued = false;
                root._runSave(root._queuedSaveMode, root._queuedSaveScale);
            }
        }
    }
}
