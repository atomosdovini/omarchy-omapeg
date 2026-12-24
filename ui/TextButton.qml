import QtQuick

Rectangle {
    id: b
    required property var theme
    property string label: ""
    property bool primary: false
    signal clicked()
    height: 28
    width: t.implicitWidth + 24
    radius: 8
    color: primary ? (area.pressed ? theme.pegDark : theme.accent) : theme.alpha(theme.ink, area.pressed ? 0.16 : area.containsMouse ? 0.11 : 0.07)
    Text {
        id: t
        anchors.centerIn: parent
        textFormat: Text.PlainText
        text: b.label
        color: b.primary ? b.theme.bg : b.theme.ink
        font.family: b.theme.font
        font.pixelSize: 12
        font.weight: Font.DemiBold
    }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}
