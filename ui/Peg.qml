import QtQuick

// A peg: a glossy marble in the theme's accent colour.
Item {
    id: peg
    required property var theme
    property real d: 28
    property bool selected: false
    property bool lifted: false
    property bool dim: false
    width: d; height: d
    opacity: dim ? 0.75 : 1

    Rectangle {         // its shadow on the board
        x: peg.d * 0.08; y: peg.d * (peg.lifted ? 0.22 : 0.1)
        width: peg.d; height: peg.d; radius: peg.d / 2
        color: "#000000"
        opacity: peg.lifted ? 0.28 : 0.22
    }
    Rectangle {
        id: ball
        anchors.fill: parent
        radius: width / 2
        scale: peg.selected ? 1.1 : 1
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutBack } }
        color: peg.theme.peg
        border.width: peg.selected ? 2 : 1
        border.color: peg.selected ? peg.theme.ink : peg.theme.pegDark
        Rectangle {     // light from above
            x: parent.width * 0.14; y: parent.height * 0.08
            width: parent.width * 0.72; height: parent.height * 0.56
            radius: height / 2
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.42) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.0) }
            }
        }
        Rectangle {     // the glint
            x: parent.width * 0.27; y: parent.height * 0.17
            width: parent.width * 0.2; height: width; radius: width / 2
            color: "#ffffff"; opacity: 0.55
        }
    }
}
