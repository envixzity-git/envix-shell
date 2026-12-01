
import QtQuick
import QtQuick.Controls
import QtQuick.Window
import Quickshell
import Quickshell.Widgets

Item {
    id: root

    width: 42
    height: 36

    property bool opened: false

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: mouse.containsMouse ? "#334a78" : "#182744"

        Text {
            anchors.centerIn: parent
            text: ""
            color: "#7aa2f7"
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 18
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.opened = !root.opened
        }
    }

    PopupWindow {
        id: launcher

        anchor.window: root.Window.window
        anchor.rect.x: (root.Window.window.width - width) / 2
        anchor.rect.y: (Screen.height - height) / 2

        width: 440
        height: 540

        visible: root.opened
        grabFocus: true

        onVisibleChanged: {
            if (!visible)
                root.opened = false
        }

        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 16
            color: "#0b1428"
            border.color: "#557aa2f7"
            border.width: 1

            Column {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 14

                Text {
                    text: "APPLICATIONS"
                    color: "#7aa2f7"
                    font.pixelSize: 19
                    font.bold: true
                }

                Rectangle {
                    width: parent.width
                    height: 42
                    radius: 10
                    color: "#182744"
                    border.color: "#334a78"

                    TextInput {
                        id: search

                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12

                        verticalAlignment: TextInput.AlignVCenter
                        color: "#c0caf5"
                        font.pixelSize: 14
                        clip: true

                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: "Search applications..."
                            color: "#7986a8"
                            visible: search.text.length === 0
                        }

                        Keys.onEscapePressed: {
                            root.opened = false
                        }
                    }
                }

                ListView {
                    id: appList

                    width: parent.width
                    height: parent.height - 75
                    clip: true
                    spacing: 5

                    model: DesktopEntries.applications

                    delegate: Rectangle {
                        required property var modelData

                        property bool matches:
                            modelData.name.toLowerCase().includes(search.text.toLowerCase()) ||
                            (modelData.genericName || "").toLowerCase().includes(search.text.toLowerCase())

                        width: appList.width
                        height: matches ? 54 : 0
                        visible: matches
                        radius: 9

                        color: appMouse.containsMouse ? "#253858" : "#111c33"

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 12

                            IconImage {
                                width: 32
                                height: 32
                                anchors.verticalCenter: parent.verticalCenter

                                source: Quickshell.iconPath(
                                    modelData.icon,
                                    "application-x-executable"
                                )
                            }

                            Text {
                                width: parent.width - 50
                                height: parent.height

                                text: modelData.name
                                color: "#c0caf5"
                                font.pixelSize: 14
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: appMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                modelData.execute()
                                root.opened = false
                                search.text = ""
                            }
                        }
                    }
                }
            }
        }
    }
}
