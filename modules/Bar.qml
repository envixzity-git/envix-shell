import QtQuick
import "../components"
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    anchors { top: true; left: true; right: true }
    margins { top: 6; left: 8; right: 8 }
    implicitHeight: 40
    color: "transparent"

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [bar.sink] }

    readonly property var bat: UPower.displayDevice
    readonly property int batPct: Math.round((bat?.percentage ?? 0) * 100)
    readonly property bool charging: bat?.state === UPowerDeviceState.Charging

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: Theme.bg
        border.color: Theme.border
        border.width: 1
    }

    // Left
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 10
        spacing: 12

        AppLauncher {}
        Item { Layout.fillWidth: true }

        Tray { Layout.alignment: Qt.AlignVCenter }

        Ram {}

        Pill {
            visible: bar.sink?.audio != null
            text: {
                const a = bar.sink?.audio;
                if (!a) return "";
                return (a.muted ? "\uf026" : "\uf028") + "  " + Math.round(a.volume * 100) + "%";
            }
            fg: bar.sink?.audio?.muted ? Theme.muted : Theme.fg
            onClicked: bar.sink.audio.muted = !bar.sink.audio.muted
            onScrolled: d => {
                const a = bar.sink.audio;
                a.volume = Math.max(0, Math.min(1, a.volume + (d > 0 ? 0.05 : -0.05)));
            }
        }

        Pill {
            visible: bar.bat?.isPresent ?? false
            text: {
                const p = bar.batPct;
                const icon = bar.charging ? "\uf0e7"
                    : p > 85 ? "\uf240" : p > 60 ? "\uf241" : p > 35 ? "\uf242" : p > 10 ? "\uf243" : "\uf244";
                return icon + "  " + p + "%";
            }
            fg: bar.charging ? Theme.accent : bar.batPct <= 15 ? Theme.crit : bar.batPct <= 30 ? Theme.warn : Theme.text
        }
    }

    // Center
    Text {
        anchors.centerIn: parent
        text: Qt.formatDateTime(clock.date, "ddd d MMM   hh:mm ap")
        color: Theme.fg
        font.family: Theme.font
        font.pixelSize: 14
        font.bold: true
    }
}
