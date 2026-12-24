import QtQuick
import qs.Ui as Ui
import qs.Commons as Commons
import "core"

// A small cross of pegs. Click: open or minimize the game (opens it when
// closed). Middle-click: a new game.
Ui.BarWidget {
    id: root
    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight

    Ui.WidgetButton {
        id: button
        anchors.fill: parent
        bar: root.bar
        text: " "
        labelVisible: false
        fixedWidth: root.vertical ? -1 : mark.width + 14
        fixedHeight: root.vertical ? Commons.Style.bar.iconSlot : -1
        tooltipText: Bridge.tooltip
        onPressed: function (b) {
            if (b === Qt.MiddleButton) Bridge.newGameRequested()
            else Bridge.toggleRequested()
        }

        // five pegs in a plus, the middle one empty while a game is going
        Item {
            id: mark
            readonly property real s: Commons.Style.bar.iconCanvas
            readonly property real d: s * 0.26
            width: s; height: s
            anchors.centerIn: parent
            scale: button.pressScale
            opacity: Bridge.view === "closed" ? 0.6 : 1
            Repeater {
                model: [[0.5, 0.15], [0.15, 0.5], [0.5, 0.5], [0.85, 0.5], [0.5, 0.85]]
                Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool centre: index === 2
                    width: mark.d; height: mark.d; radius: mark.d / 2
                    x: modelData[0] * mark.s - mark.d / 2
                    y: modelData[1] * mark.s - mark.d / 2
                    color: centre ? (Bridge.done ? Commons.Color.accent : "transparent") : button.foreground
                    border.width: centre && !Bridge.done ? Math.max(1, mark.s * 0.07) : 0
                    border.color: button.foreground
                }
            }
        }
    }
}
