pragma Singleton
import QtQuick

// Shared between the service, which owns the game, and the bar widget, a
// small view of it. Plain data plus request signals.
QtObject {
    property bool ready: false
    property string view: "open"    // open | min | closed
    property int pegs: 0
    property bool done: false
    property string tooltip: "OmaPeg"

    signal toggleRequested()
    signal newGameRequested()
}
