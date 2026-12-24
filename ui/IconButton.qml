import QtQuick

// A small round header button; its content is drawn by the caller in `ink`.
Item {
    id: b
    required property var theme
    property string tip: ""
    property bool on: false
    readonly property color ink: enabled ? theme.ink : theme.alpha(theme.ink, 0.3)
    signal clicked()
    width: 28; height: 28

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: b.theme.alpha(b.theme.ink, area.pressed ? 0.16 : (area.containsMouse || b.on) ? 0.09 : 0)
        Behavior on color { ColorAnimation { duration: 90 } }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        enabled: b.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: b.clicked()
    }
}
