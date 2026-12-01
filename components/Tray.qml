import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

Row {
    spacing: 8

    Repeater {
        model: SystemTray.items

        Item {
            id: entry
            required property var modelData

            width: 20
            height: 20

            IconImage {
                anchors.fill: parent
                source: entry.modelData.icon
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor

                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton)
                        entry.modelData.activate();
                    else if (mouse.button === Qt.MiddleButton)
                        entry.modelData.secondaryActivate();
                    else if (entry.modelData.hasMenu) {
                        const p = entry.mapToItem(null, 0, entry.height + 4);
                        entry.modelData.display(entry.QsWindow.window, p.x, p.y);
                    }
                }
            }
        }
    }
}
