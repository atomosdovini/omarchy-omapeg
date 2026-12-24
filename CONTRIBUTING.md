# Contributing to OmaPeg

Thanks for helping. Issues and pull requests are welcome.

## Layout

- `engine/` is plain JavaScript (`.pragma library`) with no Qt in it: the rules and saved-state checks (`Game.js`), the shortcut helpers (`Keys.js`) and the strings in English and Portuguese (`Strings.js`). All the logic that can be tested lives here.
- `core/` holds the QML services: `Store` (the saved game), `Shortcuts` (the runtime key bind) and `Bridge` (what the bar widget sees).
- `ui/` holds what you see: `GameLayer` (one fixed transparent layer on the board's screen), `GameCard` (header, board, end-of-game panel), `Menu`, `Peg` and a few buttons. The card moves inside a layer that never moves or resizes, so dragging and minimizing stay smooth.
- `Service.qml` and `BarWidget.qml` are the plugin's entry points (see `manifest.json`).

## Working on it

```sh
node tests/run.mjs                 # the engine tests; they must stay green
node scripts/solve.mjs english 24  # can this start end with one peg?
scripts/dev-sync                   # copy the checkout into your plugins folder and restart the shell
omarchy-shell omapeg status        # JSON: the game as the shell sees it
```

`scripts/dev-sync` restarts the Omarchy shell (QML is cached), which briefly restarts your bar.

## Rules for changes

- Every `Text` uses `textFormat: Text.PlainText`.
- Never write `state.json` after a read error; anything read from disk goes through `Game.normalize`.
- Never take keyboard focus; the game is played with the mouse.
- Add new strings to both languages in `engine/Strings.js` (a test checks this).
