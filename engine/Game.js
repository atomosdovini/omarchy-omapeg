.pragma library

// Peg solitaire rules. A board is a flat array of cells, row by row:
//   -1 no hole, 0 empty hole, 1 peg.
// A move jumps a peg over a neighbouring peg (up, down, left or right) into
// the empty hole right behind it; the jumped peg is removed.

var LAYOUTS = {
    english: {
        rows: ["  ###  ", "  ###  ", "#######", "#######", "#######", "  ###  ", "  ###  "],
        start: 24,          // the centre
        centre: 24
    },
    european: {
        rows: ["  ###  ", " ##### ", "#######", "#######", "#######", " ##### ", "  ###  "],
        start: 10,          // the centre start cannot end in one peg on this board
        centre: 24
    }
}
var NAMES = ["english", "european"]
var SIZE = 7

function layoutName(name) { return LAYOUTS[name] ? name : "english" }

function holes(name) {
    var l = LAYOUTS[layoutName(name)]
    var out = []
    for (var r = 0; r < SIZE; r++)
        for (var c = 0; c < SIZE; c++) out.push(l.rows[r].charAt(c) === "#" ? 1 : -1)
    return out
}

function newBoard(name) {
    var l = LAYOUTS[layoutName(name)]
    var cells = holes(name)
    cells[l.start] = 0
    return cells
}

var DIRS = [[-1, 0], [1, 0], [0, -1], [0, 1]]

function at(cells, r, c) {
    if (r < 0 || c < 0 || r >= SIZE || c >= SIZE) return -1
    return cells[r * SIZE + c]
}

function movesFrom(cells, i) {
    var out = []
    if (cells[i] !== 1) return out
    var r = Math.floor(i / SIZE), c = i % SIZE
    for (var d = 0; d < 4; d++) {
        var dr = DIRS[d][0], dc = DIRS[d][1]
        if (at(cells, r + dr, c + dc) === 1 && at(cells, r + 2 * dr, c + 2 * dc) === 0)
            out.push({ from: i, over: (r + dr) * SIZE + c + dc, to: (r + 2 * dr) * SIZE + c + 2 * dc })
    }
    return out
}

function allMoves(cells) {
    var out = []
    for (var i = 0; i < cells.length; i++) out = out.concat(movesFrom(cells, i))
    return out
}

function find(cells, from, to) {
    var ms = movesFrom(cells, from)
    for (var i = 0; i < ms.length; i++) if (ms[i].to === to) return ms[i]
    return null
}

function apply(cells, m) {
    var next = cells.slice()
    next[m.from] = 0; next[m.over] = 0; next[m.to] = 1
    return next
}

function revert(cells, m) {
    var next = cells.slice()
    next[m.from] = 1; next[m.over] = 1; next[m.to] = 0
    return next
}

function pegs(cells) {
    var n = 0
    for (var i = 0; i < cells.length; i++) if (cells[i] === 1) n++
    return n
}

function over(cells) { return allMoves(cells).length === 0 }

// { done, pegs, won (one peg left), perfect (that peg in the centre) }
function result(cells, name) {
    var n = pegs(cells)
    var done = over(cells)
    var won = n === 1
    return { done: done, pegs: n, won: won, perfect: won && cells[LAYOUTS[layoutName(name)].centre] === 1 }
}

// ------------------------------------------------------------ saved state
var VIEWS = ["open", "min", "closed"]
var SIZES = ["s", "m", "l"]

function defaults() {
    return {
        version: 1,
        layout: "english",
        cells: newBoard("english"),
        history: [],
        view: "open",
        monitor: "",
        x: -1, y: -1,       // fractions of the monitor's usable area; -1 = not placed yet
        edge: "right",
        size: "m",
        stats: { games: 0, wins: 0, perfect: 0, best: 0 },
        counted: false      // this game's result is already in the stats
    }
}

function num(v, lo, hi, dflt) {
    var n = Number(v)
    if (!isFinite(n)) return dflt
    return Math.max(lo, Math.min(hi, n))
}
function count(v) { var n = Math.floor(Number(v)); return isFinite(n) && n > 0 ? Math.min(n, 1e9) : 0 }

// Anything read from disk goes through here: a hand-edited or damaged file
// can give a fresh board, never a broken one.
function normalize(raw) {
    var s = defaults()
    if (!raw || typeof raw !== "object") return s
    s.layout = layoutName(raw.layout)
    var shape = holes(s.layout)
    var cells = Array.isArray(raw.cells) && raw.cells.length === shape.length ? raw.cells : null
    var ok = !!cells
    if (ok) for (var i = 0; i < shape.length; i++) {
        var v = cells[i]
        if (shape[i] === -1 ? v !== -1 : (v !== 0 && v !== 1)) { ok = false; break }
    }
    s.cells = ok ? cells.slice() : newBoard(s.layout)
    // keep the history only while it replays back to a fresh board
    var hist = ok && Array.isArray(raw.history) ? raw.history : []
    var back = s.cells.slice(), clean = []
    for (var h = hist.length - 1; h >= 0; h--) {
        var m = hist[h]
        if (!m || typeof m !== "object") { clean = null; break }
        var f = Math.floor(m.from), o = Math.floor(m.over), t = Math.floor(m.to)
        if (back[t] !== 1 || back[f] !== 0 || back[o] !== 0) { clean = null; break }
        var mv = { from: f, over: o, to: t }
        back = revert(back, mv)
        if (!find(back, f, t)) { clean = null; break }
        clean.unshift(mv)
    }
    s.history = clean || []
    s.view = VIEWS.indexOf(raw.view) >= 0 ? raw.view : "open"
    s.monitor = typeof raw.monitor === "string" ? raw.monitor.slice(0, 64) : ""
    s.x = raw.x === -1 ? -1 : num(raw.x, 0, 1, -1)
    s.y = raw.y === -1 ? -1 : num(raw.y, 0, 1, -1)
    s.edge = raw.edge === "left" ? "left" : "right"
    s.size = SIZES.indexOf(raw.size) >= 0 ? raw.size : "m"
    var st = raw.stats && typeof raw.stats === "object" ? raw.stats : {}
    s.stats = { games: count(st.games), wins: count(st.wins), perfect: count(st.perfect), best: Math.min(count(st.best), 37) }
    s.counted = raw.counted === true
    return s
}

// Stats once per finished game: games, wins, perfect, best (fewest pegs left).
function record(stats, res) {
    var s = { games: stats.games + 1, wins: stats.wins, perfect: stats.perfect, best: stats.best }
    if (res.won) s.wins++
    if (res.perfect) s.perfect++
    if (!s.best || res.pegs < s.best) s.best = res.pegs
    return s
}
