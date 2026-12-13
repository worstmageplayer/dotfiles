pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick

Singleton {
    id: root

    function lock() {
        lockProcess.running = true;
    }

    function logout() {
        Hyprland.dispatch("hl.dsp.exit()");
    }

    function suspend() {
        suspendProcess.running = true;
    }

    function reboot() {
        rebootProcess.running = true;
    }

    function poweroff() {
        poweroffProcess.running = true;
    }

    Process {
        id: lockProcess
        command: ["loginctl", "lock-session"]
    }

    Process {
        id: suspendProcess
        command: ["systemctl", "suspend"]
    }

    Process {
        id: rebootProcess
        command: ["systemctl", "reboot"]
    }

    Process {
        id: poweroffProcess
        command: ["systemctl", "poweroff"]
    }
}
