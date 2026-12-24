// OmaPeg engine tests. Run: node tests/run.mjs
import fs from "node:fs"
import path from "node:path"
import { stats } from "./lib.mjs"
const here = path.dirname(new URL(import.meta.url).pathname)
const files = fs.readdirSync(here).filter(f => f.endsWith(".test.mjs")).sort()
for (const f of files) { console.log(f); await import(path.join(here, f)) }
console.log(`\n${stats.passed} passed, ${stats.failed} failed`)
process.exit(stats.failed ? 1 : 0)
