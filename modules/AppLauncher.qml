import QtQuick
import "../components"
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets

Item {
    id: root

    implicitWidth: 38
    implicitHeight: 28

    property bool opened: false

    // Hyprland: bindr = SUPER, Super_L, global, envix:launcher
    // Every monitor has its own bar, so only the focused monitor's launcher reacts.
    GlobalShortcut {
        appid: "envix"
        name: "launcher"
        description: "Toggle app launcher"
        onPressed: {
            const mine = root.QsWindow.window?.screen?.name;
            if (Hyprland.focusedMonitor?.name === mine)
                root.opened = !root.opened;
        }
    }

    // ── Bar button ────────────────────────────────────────────
    Rectangle {
        anchors.fill: parent
        radius: 9
        color: btn.containsMouse || root.opened ? Theme.surfaceHi : Theme.surface
        Behavior on color { ColorAnimation { duration: 120 } }

        Text {
            anchors.centerIn: parent
            text: "\uf00a"   // swap for any Nerd Font glyph you like
            color: Theme.accent
            font.family: Theme.font
            font.pixelSize: 16
        }

        MouseArea {
            id: btn
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.opened = !root.opened
        }
    }

    // ── Launcher overlay (only exists while open) ─────────────
    LazyLoader {
        active: root.opened

        PanelWindow {
            id: win

            screen: root.QsWindow.window.screen
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "#66000000"

            WlrLayershell.namespace: "launcher"
            WlrLayershell.layer: WlrLayer.Overlay
            // Exclusive focus is what lets the search box receive keys
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            function launch(entry) {
                if (!entry) return;
                entry.execute();
                root.opened = false;
            }

            // Click outside the card to close
            MouseArea {
                anchors.fill: parent
                onClicked: root.opened = false
            }

            // Filtered + ranked results (replaces per-delegate hiding)
            ScriptModel {
                id: results
                values: {
                    const q = search.text.trim().toLowerCase();
                    const apps = DesktopEntries.applications.values.filter(a => !a.noDisplay);
                    if (q === "")
                        return apps.sort((a, b) => a.name.localeCompare(b.name));

                    const scored = [];
                    for (const a of apps) {
                        const name = a.name.toLowerCase();
                        let s = -1;
                        if (name.startsWith(q)) s = 0;
                        else if (name.includes(q)) s = 1;
                        else if ((a.genericName || "").toLowerCase().includes(q)
                              || (a.comment || "").toLowerCase().includes(q)) s = 2;
                        if (s >= 0) scored.push({ a, s });
                    }
                    scored.sort((x, y) => x.s - y.s || x.a.name.localeCompare(y.a.name));
                    return scored.map(x => x.a);
                }
            }

            Rectangle {
                id: card
                anchors.centerIn: parent
                width: 480
                height: 560
                radius: 16
                color: Theme.bg
                border.color: Theme.border
                border.width: 1

                // Swallow clicks inside the card
                MouseArea { anchors.fill: parent }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 14

                    Text {
                        text: "APPLICATIONS"
                        color: Theme.accent
                        font.family: Theme.font
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 42
                        radius: 10
                        color: Theme.surface
                        border.color: search.activeFocus ? Theme.accent : Theme.surfaceHi

                        TextInput {
                            id: search
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            verticalAlignment: TextInput.AlignVCenter
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: 14
                            clip: true
                            selectByMouse: true

                            Component.onCompleted: forceActiveFocus()
                            onTextChanged: list.currentIndex = 0

                            Keys.onEscapePressed: root.opened = false
                            Keys.onDownPressed: list.incrementCurrentIndex()
                            Keys.onUpPressed: list.decrementCurrentIndex()
                            Keys.onReturnPressed: win.launch(results.values[list.currentIndex])
                            Keys.onEnterPressed: win.launch(results.values[list.currentIndex])
                            Keys.onPressed: e => {
                                if (!(e.modifiers & Qt.ControlModifier)) return;
                                if (e.key === Qt.Key_J || e.key === Qt.Key_N) {
                                    list.incrementCurrentIndex(); e.accepted = true;
                                } else if (e.key === Qt.Key_K || e.key === Qt.Key_P) {
                                    list.decrementCurrentIndex(); e.accepted = true;
                                }
                            }

                            Text {
                                anchors.fill: parent
                                verticalAlignment: Text.AlignVCenter
                                text: "Search applications…"
                                color: Theme.muted
                                font: search.font
                                visible: search.text.length === 0
                            }
                        }
                    }

                    ListView {
                        id: list
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 5
                        model: results
                        currentIndex: 0
                        highlightMoveDuration: 0
                        boundsBehavior: Flickable.StopAtBounds
                        reuseItems: true

                        delegate: Rectangle {
                            id: row
                            required property var modelData
                            required property int index

                            width: list.width
                            height: 54
                            radius: 9
                            color: ListView.isCurrentItem ? Theme.surfaceHi : Theme.muted

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 12

                                IconImage {
                                    implicitSize: 32
                                    source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: row.modelData.name
                                    color: Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: 14
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: list.currentIndex = row.index
                                onClicked: win.launch(row.modelData)
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: list.count === 0
                            text: "No matches"
                            color: Theme.muted
                            font.family: Theme.font
                            font.pixelSize: 14
                        }
                    }
                }
            }
        }
    }
}
