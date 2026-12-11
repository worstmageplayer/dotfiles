pragma Singleton

import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: root

    property int batteryValue: UPower.displayDevice.percentage * 100
    property string batteryIcon: {
        if (root.batteryValue <= 10) return "󰁺"
        if (root.batteryValue <= 20) return "󰁻"
        if (root.batteryValue <= 30) return "󰁼"
        if (root.batteryValue <= 40) return "󰁽"
        if (root.batteryValue <= 50) return "󰁾"
        if (root.batteryValue <= 60) return "󰁿"
        if (root.batteryValue <= 70) return "󰂀"
        if (root.batteryValue <= 80) return "󰂁"
        if (root.batteryValue <= 90) return "󰂂"
        return "󰁹"
    }
    property var mouseBattery: UPower.devices.values.find(
        d => d.type === UPowerDeviceType.Mouse
    )
    property int mouseBatteryPercent: mouseBattery ? Math.round(mouseBattery.percentage * 100) : 0
    property int padWidth: Math.max(
        String(batteryValue).length,
        mouseBattery ? String(mouseBatteryPercent).length : 0
    )
    property string batteryText: batteryIcon + " " + String(batteryValue).padStart(padWidth, " ") + "%"
    property string mouseBatteryText: {
        if (!mouseBattery)
            return "󰍾" + " ".repeat(padWidth + 2)
        else
            return "󰍽 " + String(mouseBatteryPercent).padStart(padWidth, " ") + "%"
    }
}
