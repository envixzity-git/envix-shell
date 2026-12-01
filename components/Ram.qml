import QtQuick
import Quickshell.Io

// RAM usage pill, read from /proc/meminfo every 2s
Pill {
    id: root

    property real usedGb: 0
    property real totalGb: 0
    readonly property real fraction: totalGb > 0 ? usedGb / totalGb : 0

    text: "\uf2db  " + usedGb.toFixed(1) + "G"
    fg: fraction > 0.9 ? Theme.crit : fraction > 0.75 ? Theme.warn : Theme.fg

    FileView {
        id: meminfo
        path: "/proc/meminfo"

        onLoaded: {
            const t = meminfo.text();
            const total = parseInt(t.match(/MemTotal:\s+(\d+)/)[1]);
            const avail = parseInt(t.match(/MemAvailable:\s+(\d+)/)[1]);
            root.totalGb = total / 1048576;
            root.usedGb = (total - avail) / 1048576;
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: meminfo.reload()
    }
}