import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "../engine/Keys.js" as Keys

// SUPER + ALT + P opens or minimizes the game. The shell registers
// omapeg:toggle with Hyprland; the key is bound for this session only,
// through `hyprctl eval`, and only when nothing else uses it. Nothing is
// written to the user's config. The bind comes back after a config reload
// and goes when the plugin does.
Item {
    id: sc

    signal toggle()
    property string bound: ""

    GlobalShortcut { appid: "omapeg"; name: "toggle"; description: "OmaPeg: open or minimize the game"; onPressed: sc.toggle() }

    function apply() { if (!list.running) list.running = true }
    Process {
        id: list
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                var binds = []
                try { binds = JSON.parse(text) } catch (e) { binds = [] }
                if (!Array.isArray(binds)) binds = []
                if (sc.bound) return
                if (Keys.taken(binds, Keys.DEFAULT)) { console.info("omapeg: left alone, already bound:", Keys.DEFAULT); return }
                var lua = []
                if (Keys.ours(binds, Keys.DEFAULT)) lua.push(Keys.luaUnbind(Keys.DEFAULT))
                lua.push(Keys.luaBind(Keys.DEFAULT))
                Quickshell.execDetached(["hyprctl", "eval", lua.join("\n")])
                sc.bound = Keys.DEFAULT
            }
        }
    }
    function unbind() {
        if (sc.bound) Quickshell.execDetached(["hyprctl", "eval", Keys.luaUnbind(sc.bound)])
        sc.bound = ""
    }
    Connections {
        target: Hyprland
        // A reload drops session binds: put ours back.
        function onRawEvent(event) { if (event.name === "configreloaded") { sc.bound = ""; sc.apply() } }
    }
    Component.onCompleted: apply()
    Component.onDestruction: unbind()
}
