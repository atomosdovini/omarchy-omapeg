import QtQuick

// The ⋯ menu: undo, new game, board, size, minimize, close.
Rectangle {
    id: menu
    required property var service
    required property var theme
    signal done()

    width: 196
    height: col.implicitHeight + 12
    radius: 10
    color: theme.card
    border.width: 1
    border.color: theme.alpha(theme.ink, 0.16)

    Rectangle { z: -1; x: 0; y: 4; width: parent.width; height: parent.height; radius: parent.radius; color: "#000000"; opacity: 0.25 }
    MouseArea { anchors.fill: parent }     // keep clicks on the menu

    component Item_: Rectangle {
        id: it
        property string label: ""
        property bool check: false
        property bool active: true
        signal hit()
        width: col.width; height: 28; radius: 6
        color: ma.containsMouse && active ? menu.theme.alpha(menu.theme.ink, 0.09) : "transparent"
        Text {
            anchors.left: parent.left; anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: it.label
            color: it.active ? menu.theme.ink : menu.theme.alpha(menu.theme.ink, 0.35)
            font.family: menu.theme.font
            font.pixelSize: 12
        }
        Rectangle {
            visible: it.check
            anchors.right: parent.right; anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 7; height: 7; radius: 3.5
            color: menu.theme.accent
        }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; enabled: it.active; cursorShape: Qt.PointingHandCursor; onClicked: it.hit() }
    }
    component Sep: Rectangle { width: col.width; height: 9; color: "transparent"; Rectangle { anchors.centerIn: parent; width: parent.width - 12; height: 1; color: menu.theme.line } }
    component Label_: Text {
        width: col.width; height: 22
        leftPadding: 10; verticalAlignment: Text.AlignBottom; bottomPadding: 3
        textFormat: Text.PlainText
        color: menu.theme.muted
        font.family: menu.theme.font
        font.pixelSize: 10
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 0.6
    }

    Column {
        id: col
        x: 6; y: 6
        width: parent.width - 12
        Item_ { label: menu.service.t("undo"); active: menu.service.game.history.length > 0; onHit: { menu.service.undo(); menu.done() } }
        Item_ { label: menu.service.t("newGame"); onHit: { menu.service.restart(); menu.done() } }
        Sep {}
        Label_ { text: menu.service.t("board") }
        Item_ { label: menu.service.t("english"); check: menu.service.game.layout === "english"; onHit: { menu.service.restart("english"); menu.done() } }
        Item_ { label: menu.service.t("european"); check: menu.service.game.layout === "european"; onHit: { menu.service.restart("european"); menu.done() } }
        Label_ { text: menu.service.t("size") }
        Row {
            x: 6
            spacing: 6
            height: 32
            Repeater {
                model: ["s", "m", "l"]
                Rectangle {
                    required property string modelData
                    readonly property bool on: menu.service.game.size === modelData
                    width: 50; height: 26; radius: 6
                    anchors.verticalCenter: parent.verticalCenter
                    color: on ? menu.theme.alpha(menu.theme.accent, 0.22) : sm.containsMouse ? menu.theme.alpha(menu.theme.ink, 0.09) : menu.theme.alpha(menu.theme.ink, 0.04)
                    border.width: on ? 1 : 0
                    border.color: menu.theme.accent
                    Text {
                        anchors.centerIn: parent
                        textFormat: Text.PlainText
                        text: menu.service.t(modelData === "s" ? "small" : modelData === "m" ? "medium" : "large")
                        color: menu.theme.ink
                        font.family: menu.theme.font
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }
                    MouseArea { id: sm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: menu.service.setSize(parent.modelData) }
                }
            }
        }
        Sep {}
        Item_ { label: menu.service.t("minimize"); onHit: { menu.done(); menu.service.minimize() } }
        Item_ { label: menu.service.t("close"); onHit: { menu.done(); menu.service.close() } }
    }
}
