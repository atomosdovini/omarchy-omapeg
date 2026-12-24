import QtQuick
import qs.Commons as Commons

// Colours and sizes, derived from the current Omarchy theme: the card in the
// theme's own colours, holes pressed into it, pegs in the accent colour.
QtObject {
    id: th

    property string size: "m"

    readonly property color fg: Commons.Color.foreground
    readonly property color bg: Commons.Color.background
    readonly property color accent: Commons.Color.accent
    readonly property string font: Commons.Style.font.family
    readonly property bool dark: (bg.r * 0.299 + bg.g * 0.587 + bg.b * 0.114) < 0.5

    function mix(a, b, t) { return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1) }
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }

    readonly property color card: mix(bg, fg, dark ? 0.05 : 0.03)
    readonly property color board: mix(bg, fg, dark ? 0.1 : 0.07)
    readonly property color hole: mix(bg, Qt.rgba(0, 0, 0, 1), dark ? 0.32 : 0.14)
    readonly property color holeRim: alpha(fg, dark ? 0.1 : 0.14)
    readonly property color line: alpha(fg, 0.10)
    readonly property color ink: fg
    readonly property color muted: alpha(fg, 0.55)
    readonly property color peg: accent
    readonly property color pegLight: mix(accent, Qt.rgba(1, 1, 1, 1), 0.45)
    readonly property color pegDark: mix(accent, Qt.rgba(0, 0, 0, 1), 0.35)
    readonly property color target: alpha(accent, 0.55)

    readonly property real cell: size === "s" ? 34 : size === "l" ? 50 : 40
    readonly property real pad: Math.round(cell * 0.4)
    readonly property real header: 38
    readonly property real cardW: cell * 7 + pad * 2
    readonly property real cardH: header + cell * 7 + pad * 2 + 26
    readonly property real radius: 12
    readonly property real tabW: 10
    readonly property real tabH: 88
}
