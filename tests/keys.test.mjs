import { load, test, assert, plain } from "./lib.mjs"
const K = load("Keys.js")

test("hyprKey reads modifiers and key", () => {
  assert.deepEqual(plain(K.hyprKey("SUPER + ALT + P")), { mask: 72, key: "P" })
})
test("taken sees a foreign bind, not ours, not other submaps", () => {
  const foreign = [{ modmask: 72, key: "p", submap: "", description: "Something" }]
  const ours = [{ modmask: 72, key: "P", submap: "", description: "OmaPeg: open or minimize the game" }]
  const sub = [{ modmask: 72, key: "P", submap: "resize", description: "x" }]
  assert.equal(K.taken(foreign, "SUPER + ALT + P"), true)
  assert.equal(K.taken(ours, "SUPER + ALT + P"), false)
  assert.equal(K.ours(ours, "SUPER + ALT + P"), true)
  assert.equal(K.taken(sub, "SUPER + ALT + P"), false)
})
test("luaBind dispatches the omapeg:toggle global", () => {
  assert.match(K.luaBind("SUPER + ALT + P"), /^hl\.bind\("SUPER \+ ALT \+ P", hl\.dsp\.global\("omapeg:toggle"\)/)
})
