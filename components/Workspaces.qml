import QtQuick
import Quickshell.Hyprland

// Hyprland only. Using Sway/i3? Swap for Quickshell.I3, or delete this file
// and its line in Bar.qml.
Row {
    spacing: 5

    Repeater {
        model: 5

        Rectangle {
            id: dot

            required property int index
            readonly property int wsId: index + 1
            readonly property bool active: Hyprland.focusedWorkspace?.id === wsId
            readonly property bool occupied: Hyprland.workspaces.values.some(w => w.id === wsId)

            width: active ? 26 : 10
            height: 10
            radius: 5
            color: active ? Theme.accent : occupied ? Theme.surfaceHi : Theme.surface

            Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 150 } }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch("workspace " + dot.wsId)
            }
        }
    }
}
