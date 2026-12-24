import QtQuick
import Quickshell
import Quickshell.Io
import "../engine/Game.js" as Game

// The game, saved in $XDG_STATE_HOME/omapeg/state.json (atomic writes).
// Writes start blocked: they are enabled after a clean read, on a first run
// (no file yet), or once a file that does not parse has been moved aside
// to state.json.bad-<time>. Any other read error keeps the game in memory
// for this session and leaves the file untouched.
Item {
    id: store

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (home + "/.local/state")) + "/omapeg"
    readonly property string path: stateDir + "/state.json"

    property var s: Game.defaults()
    property bool ready: false
    property bool writable: false
    property bool _pending: false
    property int _retries: 0

    function set(patch) {
        var c = JSON.parse(JSON.stringify(store.s))
        for (var k in patch) c[k] = patch[k]
        store.s = c
        store._pending = true
        if (store.writable) saveSoon.restart()
    }

    function flush() {
        saveSoon.stop()
        if (!store.writable || !store._pending) return
        store._pending = false
        file.setText(JSON.stringify(store.s) + "\n")
    }
    Timer { id: saveSoon; interval: 400; onTriggered: store.flush() }

    function _enableWrites() {
        store.writable = true
        Quickshell.execDetached(["mkdir", "-p", store.stateDir])
        if (store._pending) saveSoon.restart()
    }

    FileView {
        id: file
        path: store.path
        atomicWrites: true
        printErrors: false
        onLoaded: {
            var raw = null, txt = text()
            try { raw = JSON.parse(txt) } catch (e) { raw = null }
            if (raw && typeof raw === "object") {
                store.s = Game.normalize(raw)
                store._enableWrites()
            } else if (txt.trim() === "") {
                store._enableWrites()
            } else {
                console.warn("omapeg: state.json does not parse; moving it aside")
                aside.running = true
            }
            store.ready = true
        }
        onLoadFailed: function (error) {
            if (error === FileViewError.FileNotFound) store._enableWrites()
            else console.warn("omapeg: could not read state.json; not writing it this session")
            store.ready = true
        }
        // e.g. the folder was not there yet: keep the change and try once more
        onSaveFailed: {
            console.warn("omapeg: could not save state.json")
            if (store._retries++ < 3) { store._pending = true; Quickshell.execDetached(["mkdir", "-p", store.stateDir]); saveSoon.restart() }
        }
        onSaved: store._retries = 0
    }

    // mv is a rename: the damaged file is kept whole, never overwritten.
    Process {
        id: aside
        command: ["mv", "-n", "--", store.path, store.path + ".bad-" + Date.now()]
        onExited: function (code) {
            if (code === 0) store._enableWrites()
            else console.warn("omapeg: could not move state.json aside; not writing it this session")
        }
    }

    Component.onDestruction: flush()
}
