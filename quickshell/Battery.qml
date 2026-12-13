pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    id: root

    readonly property var laptopDevice: UPower.devices.values.find(d => d.isLaptopBattery) || UPower.displayDevice
    readonly property string batPath: laptopDevice && laptopDevice.nativePath ? laptopDevice.nativePath : "BAT1"
    readonly property int batteryValue: laptopDevice ? Math.round(laptopDevice.percentage * 100) : 0
    readonly property bool isCharging: laptopDevice ? laptopDevice.state === UPowerDeviceState.Charging : false
    readonly property bool isDischarging: laptopDevice ? (laptopDevice.state === UPowerDeviceState.Discharging || laptopDevice.state === UPowerDeviceState.PendingDischarge) : false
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
            if (batteryValue >= 99)
                return "Fully charged";
            if (conservationMode)
                return "Charge limited";
            return "Not charging";
        default:
            return "Battery";
        }
    }

    readonly property string batteryIcon: {
        if (root.isCharging) return "\udb80\udc84"
        if (root.batteryValue <= 10) return "\udb80\udc7a"
        if (root.batteryValue <= 20) return "\udb80\udc7b"
        if (root.batteryValue <= 30) return "\udb80\udc7c"
        if (root.batteryValue <= 40) return "\udb80\udc7d"
        if (root.batteryValue <= 50) return "\udb80\udc7e"
        if (root.batteryValue <= 60) return "\udb80\udc7f"
        if (root.batteryValue <= 70) return "\udb80\udc80"
        if (root.batteryValue <= 80) return "\udb80\udc81"
        if (root.batteryValue <= 90) return "\udb80\udc82"
        return "\udb80\udc79"
    }
    readonly property bool powerProfilesAvailable: PowerProfiles.hasPerformanceProfile
    readonly property var otherDevices: UPower.devices.values.filter(d => !d.isLaptopBattery && !d.powerSupply && d.isPresent)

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
            return "\udb80\udf7d";
        case UPowerDeviceType.Keyboard:
            return "\udb80\udf0c";
        case UPowerDeviceType.Headset:
        case UPowerDeviceType.Headphones:
            return "\udb80\udecb";
        case UPowerDeviceType.GamingInput:
            return "\udb80\udeb4";
        default:
            return "\udb80\udc79";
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
