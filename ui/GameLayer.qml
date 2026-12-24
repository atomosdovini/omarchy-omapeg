import QtQuick
import Quickshell
import Quickshell.Wayland

// The board's surface on one screen: a transparent layer above the windows
// that covers the usable area and never moves or resizes. Only the card (or,
// minimized, the edge tab) takes clicks (`mask`); everything else passes
// through to the windows below. It never takes the keyboard.
PanelWindow {
    id: layer

    required property var service
    required property var targetScreen
    property bool active: false

    readonly property var game: service.game
    readonly property var theme: service.theme
    readonly property bool minimized: game.view === "min"

    screen: targetScreen
    visible: active
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.namespace: "omapeg"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    mask: Region { item: layer.minimized && !layer.animating ? tab : card }

    readonly property real areaW: width > 0 ? width : (targetScreen ? targetScreen.width : 1920)
    readonly property real areaH: height > 0 ? height : (targetScreen ? targetScreen.height : 1080)

    // ------------------------------------------------------------ geometry
    function clamp(v, lo, hi) { return Math.max(lo, Math.min(hi, v)) }
    readonly property real cw: theme.cardW
    readonly property real ch: theme.cardH
    // stored as fractions of the area; not placed yet: upper right
    readonly property real storedX: game.x < 0 ? areaW - cw - 40 : clamp(Math.round(game.x * areaW), 0, areaW - cw)
    readonly property real storedY: game.y < 0 ? 40 : clamp(Math.round(game.y * areaH), 0, areaH - ch)
    property var live: null                 // position while dragging
    readonly property real cardX: live ? live.x : storedX
    readonly property real cardY: live ? live.y : storedY

    readonly property string edge: game.edge === "left" ? "left" : "right"
    property bool tabHover: false
    readonly property real tabY: clamp(cardY + ch / 2 - theme.tabH / 2, 0, areaH - theme.tabH)

    property bool animating: false
    onMinimizedChanged: { animating = true; settleAnim.restart() }
    Timer { id: settleAnim; interval: 280; onTriggered: layer.animating = false }
    property bool settled: false
    Timer { running: layer.visible; interval: 60; onTriggered: layer.settled = true }

    function dragBy(dx, dy) {
        live = { x: clamp(cardX + dx, 0, areaW - cw), y: clamp(cardY + dy, 0, areaH - ch) }
    }
    // Drop: snap flush to an edge within 24 px; remember the side it is nearest.
    function dragDone() {
        if (!live) return
        var x = live.x, y = live.y, t = 24
        if (x <= t) x = 0
        else if (areaW - (x + cw) <= t) x = areaW - cw
        if (y <= t) y = 0
        else if (areaH - (y + ch) <= t) y = areaH - ch
        var side = x + cw / 2 < areaW / 2 ? "left" : "right"
        service.place(Math.round(x / areaW * 10000) / 10000, Math.round(y / areaH * 10000) / 10000, side, targetScreen ? targetScreen.name : "")
        live = null
    }

    Item { id: content; anchors.fill: parent }

    // ------------------------------------------------------------ card
    GameCard {
        id: card
        parent: content
        service: layer.service
        theme: layer.theme
        width: layer.cw
        height: layer.ch
        x: layer.minimized ? (layer.edge === "left" ? -layer.cw * 0.6 : layer.areaW - layer.cw * 0.4) : layer.cardX
        y: layer.minimized ? layer.tabY + layer.theme.tabH / 2 - layer.ch / 2 : layer.cardY
        scale: layer.minimized ? 0.2 : 1
        opacity: layer.minimized ? 0 : 1
        visible: opacity > 0.01
        Behavior on x { enabled: layer.settled && !layer.live; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Behavior on y { enabled: layer.settled && !layer.live; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Behavior on scale { enabled: layer.settled; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 200 } }
        onDragBy: function (dx, dy) { layer.dragBy(dx, dy) }
        onDragDone: layer.dragDone()
    }

    // ------------------------------------------------------------ tab
    Item {
        id: tab
        parent: content
        visible: layer.minimized || layer.animating
        opacity: layer.minimized ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 180 } }
        readonly property bool onLeft: layer.edge === "left"
        readonly property color dot: layer.theme ? layer.theme.bg : "black"
        width: layer.tabHover ? 230 : 22
        height: layer.theme.tabH
        x: onLeft ? 0 : layer.areaW - width
        y: layer.tabY

        // the strip, flush with the edge, with three pegs on it
        Rectangle {
            id: strip
            width: layer.tabHover ? 14 : 9
            Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            height: parent.height
            x: tab.onLeft ? 0 : parent.width - width
            radius: 5
            color: layer.theme.peg
            Rectangle { width: 5; height: parent.height; color: parent.color; x: tab.onLeft ? 0 : parent.width - 5 }
            Column {
                anchors.centerIn: parent
                spacing: 6
                Repeater {
                    model: 3
                    Rectangle { width: 4; height: 4; radius: 2; color: tab.dot; opacity: 0.75 }
                }
            }
        }
        Rectangle {
            visible: layer.tabHover
            x: tab.onLeft ? strip.width + 6 : parent.width - strip.width - 6 - width
            anchors.verticalCenter: parent.verticalCenter
            width: peek.implicitWidth + 20
            height: peek.implicitHeight + 12
            radius: 8
            color: layer.theme.card
            border.width: 1
            border.color: layer.theme.line
            Text {
                id: peek
                anchors.centerIn: parent
                textFormat: Text.PlainText
                text: layer.service.t("title") + " · " + layer.service.pegsLabel(layer.service.res.pegs)
                color: layer.theme.ink
                font.family: layer.theme.font
                font.pixelSize: 12
            }
        }
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: layer.tabHover = containsMouse && layer.minimized
            onClicked: { layer.tabHover = false; layer.service.open() }
        }
    }
}
