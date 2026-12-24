import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.Commons as Commons
import "core"
import "ui"
import "engine/Game.js" as Game
import "engine/Strings.js" as Strings

// OmaPeg: peg solitaire ("Resta 1") on the desktop. Runs inside
// omarchy-shell: one small board above the windows that minimizes into a
// tab on the screen edge and remembers everything between sessions.
Item {
    id: root

    property var shell: null
    property var manifest: null

    Store { id: store }
    Theme { id: theme; size: store.s.size }
    readonly property alias store: store
    readonly property alias theme: theme

    readonly property string lang: Commons.I18n.language
    function t() { return Strings.t.apply(null, [root.lang].concat(Array.prototype.slice.call(arguments))) }
    function pegsLabel(n) { return Strings.pegsLabel(root.lang, n) }

    readonly property var game: store.s
    readonly property var res: Game.result(game.cells, game.layout)

    // ------------------------------------------------------------ where
    property int revision: 0
    readonly property string focusedMonitor: Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
    function screenNamed(name) {
        var sc = Quickshell.screens
        for (var i = 0; i < sc.length; i++) if (sc[i].name === name) return sc[i]
        return null
    }
    // The board's monitor: where it was left, or the focused one if that is gone.
    readonly property string monitor: {
        var r = root.revision
        if (game.monitor && screenNamed(game.monitor)) return game.monitor
        if (focusedMonitor && screenNamed(focusedMonitor)) return focusedMonitor
        var sc = Quickshell.screens
        return sc.length ? sc[0].name : ""
    }
    function fullscreenOn(name) {
        var r = root.revision
        var mons = Hyprland.monitors.values
        for (var i = 0; i < mons.length; i++)
            if (mons[i].name === name) return !!mons[i].activeWorkspace && mons[i].activeWorkspace.hasFullscreen === true
        return false
    }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            switch (event.name) {
            case "workspace": case "workspacev2": case "focusedmon": case "focusedmonv2":
            case "monitoradded": case "monitoraddedv2": case "monitorremoved": case "monitorremovedv2":
            case "fullscreen": case "moveworkspace": case "moveworkspacev2": case "closewindow":
                Hyprland.refreshMonitors()
                root.revision++
                settle.restart()
                break
            }
        }
    }
    Timer { id: settle; interval: 120; onTriggered: root.revision++ }
    Component.onCompleted: { Hyprland.refreshMonitors(); root.revision++ }

    // ------------------------------------------------------------ play
    property int selected: -1
    // the last move, for the card's jump animation
    property var lastMove: null
    property int moveSerial: 0

    function select(i) {
        if (i === selected || Game.movesFrom(game.cells, i).length === 0) { selected = -1; return }
        selected = i
    }
    function targetsOf(i) {
        return i < 0 ? [] : Game.movesFrom(game.cells, i).map(function (m) { return m.to })
    }
    function play(from, to, animate) {
        var m = Game.find(game.cells, from, to)
        if (!m) return false
        var cells = Game.apply(game.cells, m)
        var patch = { cells: cells, history: game.history.concat([m]) }
        var r = Game.result(cells, game.layout)
        if (r.done && !game.counted) { patch.stats = Game.record(game.stats, r); patch.counted = true }
        selected = -1
        lastMove = animate ? m : null
        store.set(patch)
        moveSerial++
        return true
    }
    function undo() {
        var h = game.history
        if (!h.length) return
        var m = h[h.length - 1]
        selected = -1
        lastMove = null
        // an undone finish no longer counts as a new game when it is finished again
        store.set({ cells: Game.revert(game.cells, m), history: h.slice(0, h.length - 1) })
        moveSerial++
    }
    function restart(layout) {
        var l = layout ? Game.layoutName(layout) : game.layout
        selected = -1
        lastMove = null
        store.set({ layout: l, cells: Game.newBoard(l), history: [], counted: false })
        moveSerial++
    }

    // ------------------------------------------------------------ view
    function setView(v) {
        var patch = { view: v }
        // opening brings the board to the monitor you are on
        if (v === "open" && game.view !== "open" && focusedMonitor && focusedMonitor !== game.monitor) patch.monitor = focusedMonitor
        selected = -1
        store.set(patch)
    }
    function open() { setView("open") }
    function minimize() { setView("min") }
    function close() { setView("closed") }
    function toggle() { setView(game.view === "open" ? "min" : "open") }
    function place(fx, fy, edge, monitor) { store.set({ x: fx, y: fy, edge: edge, monitor: monitor }) }
    function setSize(s) { store.set({ size: s }) }

    // ------------------------------------------------------------ surfaces
    Variants {
        model: Quickshell.screens
        delegate: GameLayer {
            required property var modelData
            service: root
            targetScreen: modelData
            active: store.ready && root.game.view !== "closed" && modelData.name === root.monitor
                    && !root.fullscreenOn(modelData.name)
        }
    }

    Shortcuts { onToggle: root.toggle() }

    // ------------------------------------------------------------ bar widget
    Binding { target: Bridge; property: "ready"; value: store.ready }
    Binding { target: Bridge; property: "view"; value: root.game.view }
    Binding { target: Bridge; property: "pegs"; value: root.res.pegs }
    Binding { target: Bridge; property: "done"; value: root.res.done }
    Binding {
        target: Bridge; property: "tooltip"
        value: root.game.view === "closed" ? root.t("barClosed") : root.t("bar", root.pegsLabel(root.res.pegs))
    }
    Connections {
        target: Bridge
        function onToggleRequested() { root.toggle() }
        function onNewGameRequested() { root.restart(); root.open() }
    }

    // ------------------------------------------------------------ IPC
    // omarchy-shell omapeg <command>
    Commons.ShellIpc {
        target: "omapeg"
        function toggle(): void { root.toggle() }
        function open(): void { root.open() }
        function minimize(): void { root.minimize() }
        function close(): void { root.close() }
        function restart(): void { root.restart() }
        function undo(): void { root.undo() }
        function board(name: string): string {
            if (["english", "european"].indexOf(name) < 0) return "board: english | european"
            root.restart(name); return "ok"
        }
        function size(name: string): string {
            if (["s", "m", "l"].indexOf(name) < 0) return "size: s | m | l"
            root.setSize(name); return "ok"
        }
        function status(): string {
            return JSON.stringify({
                ready: store.ready, writable: store.writable, view: root.game.view, monitor: root.monitor,
                layout: root.game.layout, pegs: root.res.pegs, done: root.res.done, won: root.res.won,
                perfect: root.res.perfect, moves: root.game.history.length, stats: root.game.stats
            })
        }
    }
}
