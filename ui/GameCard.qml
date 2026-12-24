import QtQuick
import "../engine/Game.js" as Game

// The card: a header you drag it by (title, pegs left, undo, minimize, ⋯),
// the board, and a line of help or stats. Played with the mouse only: click
// a peg and then where it lands, or drag it there; right-click undoes.
Item {
    id: card

    required property var service
    required property var theme
    signal dragBy(real dx, real dy)
    signal dragDone()

    readonly property var game: service.game
    readonly property var res: service.res
    readonly property real cell: theme.cell
    readonly property var targets: service.targetsOf(dragging ? pressIdx : service.selected)
    property bool menuOpen: false

    Connections {
        target: card.service.store
        function onSChanged() { if (card.game.view !== "open") card.menuOpen = false }
    }

    // ------------------------------------------------------------ body
    Rectangle {            // soft shadow
        x: 0; y: 6; width: parent.width; height: parent.height
        radius: card.theme.radius + 2
        color: "#000000"
        opacity: 0.22
    }
    Rectangle {
        id: body
        anchors.fill: parent
        radius: card.theme.radius
        color: card.theme.card
        border.width: 1
        border.color: card.theme.line
    }

    // ------------------------------------------------------------ header
    Item {
        id: header
        width: parent.width
        height: card.theme.header

        MouseArea {
            anchors.fill: parent
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property real px: 0
            property real py: 0
            onPressed: function (m) { px = m.x; py = m.y; card.menuOpen = false }
            onPositionChanged: function (m) { if (pressed) card.dragBy(m.x - px, m.y - py) }
            onReleased: card.dragDone()
            onDoubleClicked: card.service.minimize()
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Rectangle {     // a peg, the mark
                width: 10; height: 10; radius: 5
                anchors.verticalCenter: parent.verticalCenter
                color: card.theme.peg
            }
            Text {
                textFormat: Text.PlainText
                text: card.service.t("title")
                color: card.theme.ink
                font.family: card.theme.font
                font.pixelSize: 13
                font.weight: Font.DemiBold
                anchors.verticalCenter: parent.verticalCenter
            }
            Rectangle {
                height: 18
                width: count.implicitWidth + 12
                radius: 9
                color: card.theme.alpha(card.theme.accent, 0.16)
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    id: count
                    anchors.centerIn: parent
                    textFormat: Text.PlainText
                    text: card.res.pegs
                    color: card.theme.ink
                    font.family: card.theme.font
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
            }
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            IconButton {
                theme: card.theme
                enabled: card.game.history.length > 0
                tip: card.service.t("undo")
                onClicked: card.service.undo()
                // a curved arrow back
                Canvas {
                    anchors.centerIn: parent
                    width: 14; height: 14
                    property color c: parent.ink
                    onCChanged: requestPaint()
                    onPaint: {
                        var g = getContext("2d")
                        g.reset()
                        g.strokeStyle = c; g.fillStyle = c; g.lineWidth = 1.6; g.lineCap = "round"
                        g.beginPath(); g.arc(7.5, 8, 4.5, Math.PI * 1.05, Math.PI * 2.35, false); g.stroke()
                        g.beginPath(); g.moveTo(0.8, 6.6); g.lineTo(5.4, 6.4); g.lineTo(2.6, 2.6); g.closePath(); g.fill()
                    }
                }
            }
            IconButton {
                theme: card.theme
                tip: card.service.t("minimize")
                onClicked: card.service.minimize()
                Rectangle { anchors.centerIn: parent; width: 11; height: 1.8; radius: 1; color: parent.ink }
            }
            IconButton {
                theme: card.theme
                tip: ""
                on: card.menuOpen
                onClicked: card.menuOpen = !card.menuOpen
                Row {
                    anchors.centerIn: parent
                    spacing: 3
                    Repeater { model: 3; Rectangle { width: 3.4; height: 3.4; radius: 1.7; color: parent.parent.ink } }
                }
            }
        }
    }

    // ------------------------------------------------------------ board
    Item {
        id: board
        x: card.theme.pad
        y: card.theme.header + card.theme.pad * 0.5
        width: card.cell * 7
        height: card.cell * 7

        readonly property var shape: Game.holes(card.game.layout)

        Repeater {
            model: 49
            Item {
                id: cellItem
                required property int index
                readonly property int v: card.game.cells[index]
                readonly property bool hole: board.shape[index] !== -1
                readonly property bool isTarget: card.targets.indexOf(index) >= 0
                readonly property bool isSel: card.service.selected === index && !card.dragging
                readonly property bool hidden: (card.dragging && card.pressIdx === index) || (card.flying && card.flyTo === index)
                x: (index % 7) * card.cell
                y: Math.floor(index / 7) * card.cell
                width: card.cell; height: card.cell
                visible: hole

                Rectangle {     // the plate under this hole
                    anchors.fill: parent
                    anchors.margins: -0.5
                    color: card.theme.board
                    radius: 3
                }
                Rectangle {     // the hole
                    anchors.centerIn: parent
                    width: card.cell * 0.4; height: width; radius: width / 2
                    color: card.theme.hole
                    border.width: 1
                    border.color: card.theme.holeRim
                }
                Rectangle {     // where the chosen peg can land
                    visible: cellItem.isTarget
                    anchors.centerIn: parent
                    width: card.cell * 0.62; height: width; radius: width / 2
                    color: "transparent"
                    border.width: 2
                    border.color: card.theme.target
                    SequentialAnimation on opacity {
                        running: cellItem.isTarget
                        loops: Animation.Infinite
                        NumberAnimation { from: 1; to: 0.45; duration: 650; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 0.45; to: 1; duration: 650; easing.type: Easing.InOutSine }
                    }
                }
                Peg {
                    anchors.centerIn: parent
                    theme: card.theme
                    d: card.cell * 0.72
                    visible: cellItem.v === 1 && !cellItem.hidden
                    selected: cellItem.isSel
                    dim: card.res.done
                }
            }
        }

        // the peg being dragged
        Peg {
            visible: card.dragging
            theme: card.theme
            d: card.cell * 0.72
            x: card.dragPos.x - d / 2
            y: card.dragPos.y - d / 2
            selected: true
            lifted: true
            z: 5
        }

        // the jump: a peg in flight, and the one it takes
        property real flyP: 0
        readonly property var fromPt: card.flyFrom < 0 ? Qt.point(0, 0) : Qt.point((card.flyFrom % 7 + 0.5) * card.cell, (Math.floor(card.flyFrom / 7) + 0.5) * card.cell)
        readonly property var toPt: card.flyTo < 0 ? Qt.point(0, 0) : Qt.point((card.flyTo % 7 + 0.5) * card.cell, (Math.floor(card.flyTo / 7) + 0.5) * card.cell)
        Peg {
            visible: card.flying
            theme: card.theme
            d: card.cell * 0.72
            x: board.fromPt.x + (board.toPt.x - board.fromPt.x) * board.flyP - d / 2
            y: board.fromPt.y + (board.toPt.y - board.fromPt.y) * board.flyP - Math.sin(Math.PI * board.flyP) * card.cell * 0.45 - d / 2
            scale: 1 + Math.sin(Math.PI * board.flyP) * 0.18
            lifted: true
            z: 5
        }
        Peg {
            id: taken
            visible: opacity > 0.01
            opacity: 0
            theme: card.theme
            d: card.cell * 0.72
            x: card.flyOver < 0 ? 0 : (card.flyOver % 7 + 0.5) * card.cell - d / 2
            y: card.flyOver < 0 ? 0 : (Math.floor(card.flyOver / 7) + 0.5) * card.cell - d / 2
            z: 4
        }
        ParallelAnimation {
            id: jump
            NumberAnimation { target: board; property: "flyP"; from: 0; to: 1; duration: 190; easing.type: Easing.InOutQuad }
            SequentialAnimation {
                PauseAnimation { duration: 70 }
                ParallelAnimation {
                    NumberAnimation { target: taken; property: "opacity"; from: 1; to: 0; duration: 180 }
                    NumberAnimation { target: taken; property: "scale"; from: 1; to: 0.4; duration: 180; easing.type: Easing.InCubic }
                }
            }
            onStopped: card.flying = false
        }

        // ---------------------------------------------------- input
        function cellAt(px, py) {
            var c = Math.floor(px / card.cell), r = Math.floor(py / card.cell)
            if (c < 0 || r < 0 || c > 6 || r > 6) return -1
            var i = r * 7 + c
            return board.shape[i] === -1 ? -1 : i
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            hoverEnabled: true
            property real sx: 0
            property real sy: 0
            cursorShape: {
                if (card.dragging) return Qt.ClosedHandCursor
                var i = board.cellAt(mouseX, mouseY)
                if (i < 0 || card.res.done) return Qt.ArrowCursor
                if (card.targets.indexOf(i) >= 0) return Qt.PointingHandCursor
                return Game.movesFrom(card.game.cells, i).length ? Qt.OpenHandCursor : Qt.ArrowCursor
            }
            onPressed: function (m) {
                card.menuOpen = false
                if (m.button === Qt.RightButton) { card.service.undo(); return }
                var i = board.cellAt(m.x, m.y)
                var sel = card.service.selected
                if (sel >= 0 && card.targets.indexOf(i) >= 0) { card.startJump(sel, i); card.pressIdx = -1; return }
                if (i >= 0 && card.game.cells[i] === 1 && Game.movesFrom(card.game.cells, i).length) {
                    if (sel !== i) card.service.select(i)
                    card.pressIdx = i
                    sx = m.x; sy = m.y
                } else {
                    card.service.select(-1)
                    card.pressIdx = -1
                }
            }
            onPositionChanged: function (m) {
                if (!pressed || card.pressIdx < 0) return
                if (!card.dragging && Math.abs(m.x - sx) + Math.abs(m.y - sy) > 5) card.dragging = true
                if (card.dragging) card.dragPos = Qt.point(m.x, m.y)
            }
            onReleased: function (m) {
                if (card.dragging) {
                    var i = board.cellAt(m.x, m.y)
                    var from = card.pressIdx
                    card.dragging = false
                    if (!card.service.play(from, i, false)) card.service.select(from)
                }
                card.pressIdx = -1
            }
            onCanceled: { card.dragging = false; card.pressIdx = -1 }
        }
    }

    property int pressIdx: -1
    property bool dragging: false
    property point dragPos: Qt.point(0, 0)
    property bool flying: false
    property int flyFrom: -1
    property int flyOver: -1
    property int flyTo: -1
    function startJump(from, to) {
        var m = Game.find(card.game.cells, from, to)
        if (!m) return
        jump.stop()
        flyFrom = m.from; flyOver = m.over; flyTo = m.to
        flying = true
        card.service.play(from, to, true)
        jump.start()
    }

    // ------------------------------------------------------------ the end
    Rectangle {
        id: finish
        readonly property bool show: card.res.done && !card.flying
        x: board.x - 4; y: board.y + board.height - height + 4
        width: board.width + 8
        height: endCol.implicitHeight + 28
        radius: 12
        color: card.theme.alpha(card.theme.card, 0.94)
        border.width: 1
        border.color: card.theme.line
        opacity: show ? 1 : 0
        scale: show ? 1 : 0.94
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 220 } }
        Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: function (m) { if (m.button === Qt.RightButton) card.service.undo() } }

        Column {
            id: endCol
            anchors.centerIn: parent
            width: parent.width - 28
            spacing: 6
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                textFormat: Text.PlainText
                text: card.res.perfect ? card.service.t("perfect") : card.res.won ? card.service.t("won") : card.service.t("stuck", card.res.pegs)
                color: card.res.won ? card.theme.accent : card.theme.ink
                font.family: card.theme.font
                font.pixelSize: Math.round(card.cell * 0.5)
                font.weight: Font.Bold
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                textFormat: Text.PlainText
                text: card.res.perfect ? card.service.t("perfectSub") : card.res.won ? card.service.t("wonSub") : card.service.t("stuckSub")
                color: card.theme.muted
                font.family: card.theme.font
                font.pixelSize: 12
            }
            Item { width: 1; height: 4 }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8
                TextButton { theme: card.theme; label: card.service.t("undo"); onClicked: card.service.undo() }
                TextButton { theme: card.theme; label: card.service.t("newGame"); primary: true; onClicked: card.service.restart() }
            }
        }
    }

    // ------------------------------------------------------------ footer
    Text {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 10
        anchors.bottomMargin: 9
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        textFormat: Text.PlainText
        text: card.game.stats.games === 0 ? card.service.t("tip")
              : card.service.t("stats", card.game.stats.games, card.game.stats.wins, card.game.stats.best || "–")
        color: card.theme.muted
        font.family: card.theme.font
        font.pixelSize: 11
    }

    // ------------------------------------------------------------ ⋯ menu
    Menu {
        visible: card.menuOpen
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: card.theme.header - 2
        z: 10
        service: card.service
        theme: card.theme
        onDone: card.menuOpen = false
    }
}
