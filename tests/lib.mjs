// OmaPeg engine tests. Run: node tests/run.mjs
// engine/*.js are QML JavaScript libraries (".pragma library"): plain
// functions, so they load into a Node VM context unchanged.
import fs from "node:fs"
import path from "node:path"
import vm from "node:vm"
import assert from "node:assert/strict"

const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), "..")
export function load(file) {
  const code = fs.readFileSync(path.join(root, "engine", file), "utf8").replace(/^\.pragma library\s*$/m, "")
  const ctx = vm.createContext({ Math, JSON, Date, Number, String, Object, Array, RegExp, isFinite, parseFloat, parseInt })
  vm.runInContext(code, ctx, { filename: file })
  return ctx
}
export const plain = v => JSON.parse(JSON.stringify(v))
export const stats = { passed: 0, failed: 0 }
export function test(name, fn) {
  try { fn(); stats.passed++; console.log("  ok  " + name) }
  catch (e) { stats.failed++; console.log("  FAIL " + name + "\n       " + (e && e.stack || e)) }
}
export { assert }

