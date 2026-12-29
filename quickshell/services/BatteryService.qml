pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    id: root

    readonly property var laptopDevice: UPower.devices.values.find(d => d.isLaptopBattery) || UPower.displayDevice
    readonly property string batPath: laptopDevice && laptopDevice.nativePath ? laptopDevice.nativePath : "BAT1"
    readonly property int percent: laptopDevice ? Math.round(laptopDevice.percentage * 100) : 0
    readonly property bool charging: laptopDevice ? laptopDevice.state === UPowerDeviceState.Charging : false
    readonly property bool discharging: laptopDevice ? (laptopDevice.state === UPowerDeviceState.Discharging || laptopDevice.state === UPowerDeviceState.PendingDischarge) : false
    readonly property bool hasBattery: Boolean(laptopDevice && laptopDevice.isPresent && laptopDevice.type === UPowerDeviceType.Battery)
    readonly property int lowThreshold: 20
    readonly property bool low: hasBattery && !charging && percent <= lowThreshold
    readonly property real powerRate: laptopDevice ? laptopDevice.changeRate : 0
    readonly property real timeSeconds: {
        if (!laptopDevice)
            return 0;
        if (charging)
            return laptopDevice.timeToFull;
        if (discharging)
            return laptopDevice.timeToEmpty;
        return 0;
    }
    readonly property string timeText: formatDuration(timeSeconds)
    readonly property bool healthSupported: Boolean(laptopDevice && laptopDevice.healthSupported)
    readonly property int healthPercent: laptopDevice ? Math.round(laptopDevice.healthPercentage) : 0
    readonly property real energy: laptopDevice ? laptopDevice.energy : 0
    readonly property real energyCapacity: laptopDevice ? laptopDevice.energyCapacity : 0
    readonly property bool powerProfilesAvailable: PowerProfiles.hasPerformanceProfile
    readonly property var otherDevices: UPower.devices.values.filter(d => !d.isLaptopBattery && !d.powerSupply && d.isPresent)

    property bool conservationSupported: false
    property bool conservationMode: false
    property bool conservationBusy: false

    readonly property string stateLabel: {
        if (!laptopDevice)
            return "Battery";
        switch (laptopDevice.state) {
        case UPowerDeviceState.Charging:
            return "Charging";
        case UPowerDeviceState.Discharging:
        case UPowerDeviceState.PendingDischarge:
            return "On battery";
        case UPowerDeviceState.FullyCharged:
        case UPowerDeviceState.PendingCharge:
            if (percent >= 99)
                return "Fully charged";
            if (conservationMode)
                return "Charge limited";
            return "Not charging";
        default:
            return "Battery";
        }
    }

    function refreshConservation() {
        chargeTypesFile.reload();
    }

    function toggleConservation() {
        if (!conservationSupported || conservationBusy)
            return;
        conservationBusy = true;
        conservationProc.command = [
            "busctl", "call",
            "org.freedesktop.UPower",
            "/org/freedesktop/UPower/devices/battery_" + batPath,
            "org.freedesktop.UPower.Device",
            "EnableChargeThreshold",
            "b",
            conservationMode ? "false" : "true"
        ];
        conservationProc.running = true;
    }

    function deviceIcon(type) {
        switch (type) {
        case UPowerDeviceType.Mouse:
            return "mouse";
        case UPowerDeviceType.Keyboard:
            return "keyboard";
        case UPowerDeviceType.Headset:
        case UPowerDeviceType.Headphones:
            return "headset";
        case UPowerDeviceType.GamingInput:
            return "controller";
        default:
            return "battery";
        }
    }

    function formatDuration(sec) {
        const totalMin = Math.round(sec / 60);
        if (totalMin <= 0)
            return "";
        const h = Math.floor(totalMin / 60);
        const m = totalMin % 60;
        if (h > 0 && m > 0)
            return h + " h " + m + " min";
        if (h > 0)
            return h + " h";
        return m + " min";
    }

    FileView {
        id: chargeTypesFile
        path: "/sys/class/power_supply/" + root.batPath + "/charge_types"
        printErrors: false
        onLoaded: {
            const txt = text();
            root.conservationSupported = txt.includes("Long_Life");
            root.conservationMode = txt.includes("[Long_Life]");
        }
        onLoadFailed: {
            root.conservationSupported = false;
            root.conservationMode = false;
        }
    }

    Process {
        id: conservationProc
        onExited: {
            root.conservationBusy = false;
            chargeTypesFile.reload();
        }
    }
}
