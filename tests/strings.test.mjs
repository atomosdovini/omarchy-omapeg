import { load, test, assert } from "./lib.mjs"
const S = load("Strings.js")
test("portuguese when the language starts with pt", () => {
  assert.equal(S.t("pt-BR", "title"), "Resta 1")
  assert.equal(S.t("en", "title"), "Peg Solitaire")
  assert.equal(S.t("", "title"), "Peg Solitaire")
})
test("placeholders and plurals", () => {
  assert.equal(S.t("en", "stats", 3, 1, 1), "3 games · 1 won · best 1")
  assert.equal(S.pegsLabel("pt", 1), "1 pino")
  assert.equal(S.pegsLabel("en", 12), "12 pegs")
})
test("every key exists in both languages", () => {
  const en = S.T.en, pt = S.T.pt
  assert.deepEqual(Object.keys(en).sort(), Object.keys(pt).sort())
})
