import QtQuick

// Small reusable clickable/scrollable label
Rectangle {
    id: root

    property alias text: label.text
    property color fg: Theme.fg

    signal clicked()
    signal scrolled(int delta)

    implicitHeight: 28
    implicitWidth: label.implicitWidth + 20
    radius: 9
    color: area.containsMouse ? Theme.surfaceHi : Theme.surface

    Behavior on color { ColorAnimation { duration: 120 } }

    Text {
        id: label
        anchors.centerIn: parent
        color: root.fg
        font.family: Theme.font
        font.pixelSize: 13
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
        onWheel: w => root.scrolled(w.angleDelta.y)
    }
}
