import { load, test, assert, plain } from "./lib.mjs"
const G = load("Game.js")

test("english board: 33 holes, 32 pegs, centre empty", () => {
  const b = G.newBoard("english")
  assert.equal(b.filter(v => v >= 0).length, 33)
  assert.equal(G.pegs(b), 32)
  assert.equal(b[24], 0)
})

test("european board: 37 holes, 36 pegs", () => {
  const b = G.newBoard("european")
  assert.equal(b.filter(v => v >= 0).length, 37)
  assert.equal(G.pegs(b), 36)
  assert.equal(b[10], 0)
})

test("unknown layout falls back to english", () => {
  assert.deepEqual(plain(G.newBoard("nope")), plain(G.newBoard("english")))
})

test("opening has exactly four moves, all into the centre", () => {
  const ms = plain(G.allMoves(G.newBoard("english")))
  assert.equal(ms.length, 4)
  for (const m of ms) assert.equal(m.to, 24)
})

test("apply jumps and removes; revert undoes", () => {
  const b = G.newBoard("english")
  const m = G.find(b, 10, 24)
  assert.deepEqual(plain(m), { from: 10, over: 17, to: 24 })
  const n = G.apply(b, m)
  assert.equal(n[10], 0); assert.equal(n[17], 0); assert.equal(n[24], 1)
  assert.equal(G.pegs(n), 31)
  assert.deepEqual(plain(G.revert(n, m)), plain(b))
  assert.equal(b[24], 0, "apply does not mutate")
})

test("find rejects illegal targets", () => {
  const b = G.newBoard("english")
  assert.equal(G.find(b, 10, 31), null)
  assert.equal(G.find(b, 24, 10), null)       // the empty hole is not a peg
  assert.equal(G.find(b, 0, 2), null)         // no hole
})

test("moves never go off the board or into a missing hole", () => {
  const b = G.holes("english"); b.fill(0, 0); for (let i = 0; i < 49; i++) if (G.holes("english")[i] === -1) b[i] = -1
  b[2] = 1; b[3] = 1      // top row: 2,3 pegs, 4 empty -> 2 over 3 into 4 only
  const ms = plain(G.allMoves(b))
  assert.deepEqual(ms, [{ from: 2, over: 3, to: 4 }])
})

test("result: one peg in the centre is perfect", () => {
  const b = G.holes("english").map(v => v === -1 ? -1 : 0); b[24] = 1
  assert.deepEqual(plain(G.result(b, "english")), { done: true, pegs: 1, won: true, perfect: true })
  const c = G.holes("english").map(v => v === -1 ? -1 : 0); c[2] = 1
  assert.deepEqual(plain(G.result(c, "english")), { done: true, pegs: 1, won: true, perfect: false })
})

test("result: stuck with several pegs is done, not won", () => {
  const b = G.holes("english").map(v => v === -1 ? -1 : 0); b[2] = 1; b[46] = 1
  const r = plain(G.result(b, "english"))
  assert.equal(r.done, true); assert.equal(r.won, false); assert.equal(r.pegs, 2)
})

test("normalize: garbage gives defaults", () => {
  for (const raw of [null, 5, "x", [], { cells: "no" }]) {
    const s = plain(G.normalize(raw))
    assert.deepEqual(s.cells, plain(G.newBoard("english")))
    assert.equal(s.view, "open"); assert.deepEqual(s.history, [])
  }
})

test("normalize keeps a valid game and its history", () => {
  let b = G.newBoard("english")
  const h = []
  for (const [f, t] of [[10, 24], [31, 17]]) { const m = G.find(b, f, t); h.push(m); b = G.apply(b, m) }
  const s = plain(G.normalize({ layout: "english", cells: b, history: plain(h), view: "min", edge: "left", size: "l", x: 0.3, y: 0.4, monitor: "DP-1" }))
  assert.deepEqual(s.cells, plain(b)); assert.equal(s.history.length, 2)
  assert.equal(s.view, "min"); assert.equal(s.edge, "left"); assert.equal(s.size, "l")
  assert.equal(s.x, 0.3); assert.equal(s.monitor, "DP-1")
})

test("normalize drops a history that does not replay", () => {
  const b = G.apply(G.newBoard("english"), G.find(G.newBoard("english"), 10, 24))
  const s = plain(G.normalize({ cells: b, history: [{ from: 1, over: 2, to: 3 }] }))
  assert.deepEqual(s.cells, plain(b)); assert.deepEqual(s.history, [])
})

test("normalize rejects cells that do not fit the layout", () => {
  const b = G.newBoard("english"); b[0] = 1        // a peg where there is no hole
  assert.deepEqual(plain(G.normalize({ cells: b }).cells), plain(G.newBoard("english")))
  const e = G.newBoard("english"); e[24] = 7
  assert.deepEqual(plain(G.normalize({ cells: e }).cells), plain(G.newBoard("english")))
})

test("normalize clamps numbers and stats", () => {
  const s = plain(G.normalize({ x: 9, y: "a", stats: { games: -3, wins: 2.7, best: 999 }, view: "huge", size: "xl" }))
  assert.equal(s.x, 1); assert.equal(s.y, -1); assert.equal(s.view, "open"); assert.equal(s.size, "m")
  assert.deepEqual(s.stats, { games: 0, wins: 2, perfect: 0, best: 37 })
})

test("record counts games, wins, perfect and best", () => {
  let st = { games: 0, wins: 0, perfect: 0, best: 0 }
  st = plain(G.record(st, { pegs: 5, won: false, perfect: false }))
  assert.deepEqual(st, { games: 1, wins: 0, perfect: 0, best: 5 })
  st = plain(G.record(st, { pegs: 1, won: true, perfect: true }))
  assert.deepEqual(st, { games: 2, wins: 1, perfect: 1, best: 1 })
  st = plain(G.record(st, { pegs: 3, won: false, perfect: false }))
  assert.equal(st.best, 1)
})
