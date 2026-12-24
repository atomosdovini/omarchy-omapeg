// Finds whether a board can end with one peg (used to pick the start holes).
// node scripts/solve.mjs english 24
import { load } from "../tests/lib.mjs"
const G = load("Game.js")
export function solvable(cells, maxMs = 20000) {
  const seen = new Set(), t0 = Date.now()
  const go = c => {
    if (Date.now() - t0 > maxMs) throw new Error("timeout")
    if (G.pegs(c) === 1) return true
    const k = c.join(""); if (seen.has(k)) return false; seen.add(k)
    for (const m of G.allMoves(c)) if (go(G.apply(c, m))) return true
    return false
  }
  return go(cells)
}
if (process.argv[2]) {
  const c = G.holes(process.argv[2]); c[+process.argv[3]] = 0
  console.log(process.argv[2], process.argv[3], solvable(c, 120000))
}
