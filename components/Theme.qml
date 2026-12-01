pragma Singleton
import Quickshell
import QtQuick

Singleton {
    readonly property color bg:        "#1a1a1a"
    readonly property color bgDark:    "#101010"
    readonly property color surface:   "#262626"
    readonly property color surfaceHi: "#333333"
    readonly property color border:    "#2a2a2a"

    readonly property color fg:        "#ffffff"
    readonly property color fgBright:  "#ffffff"
    readonly property color muted:     "#8a8a8a"
    readonly property color accent:    "#d8d8d8"

// status colours (used by RAM and battery)
    readonly property color warn:      "#e0af68"
    readonly property color crit:      "#f7768e"


    readonly property string font:     "JetBrainsMono Nerd Font"
    readonly property int fontSize:    13
    readonly property int radius:      12
    readonly property int barHeight:   36
    readonly property int gap:         8
}