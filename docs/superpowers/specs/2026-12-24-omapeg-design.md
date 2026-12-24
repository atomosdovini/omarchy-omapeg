# OmaPeg (Resta 1) — design

## Intent
A peg solitaire ("Resta 1") that lives on the Omarchy desktop like an OmaLayer
note: a small board floating above windows that opens and closes easily, so a
round fits between tasks. The user asked for it end to end: plugin, docs,
landing page, marketplace listing.

## What the user decided
- Opens and closes easily. A **⋯** menu in the card's corner: minimize, restart, close.
- Open: always on top. Minimized: a slim tab on the screen edge, like an
  OmaLayer note folded with Esc. One click brings it back.
- Close hides it completely; it comes back from the bar widget or a shortcut.
- It always remembers the last state: board, history, open/minimized/closed,
  position, across restarts.
- Restart starts a new game.
- Approach A: drawn on the shell's own layer (as OmaLayer), not a window and not a bar panel.

## Approaches
- **A. Own layer-shell surface** (picked). Truly on top, not in alt-tab or tiling, reuses
  OmaLayer's edge-tab design.
- B. Floating Hyprland window: easy dragging, but it shows in alt-tab, can be
  tiled, no edge tab.
- C. Bar popup: simplest, but closes on outside click, cannot stay visible.

## Design (builder's calls marked *)
- Plugin `io.github.atomosdovini.omapeg`, kinds service + bar-widget, `keepLoaded`.
- *Boards: English 33-hole cross (default) and European 37. Engine is pure JS
  (`engine/Game.js`), Node-tested.
- Play with the mouse: click a peg (its legal targets light up), click a target;
  or drag the peg onto the target. Right-click on the board = undo. No keyboard
  focus is ever taken.
- Header: title, pegs left, undo, ⋯ (Undo, New game, Board: English/European,
  Size S/M/L, Minimize, Close).
- End of game: "Resta 1!" (one peg; "perfect" if it sits in the centre) or "N left",
  with New game. *Stats: games, wins, perfect, best.
- One surface on the board's monitor, fixed full-area layer with an input mask (no
  jumps while dragging). Dragging the header moves the card; it snaps to edges.
- Minimize folds to the nearest side edge; hover shows "Resta 1 · N pegs".
- Hidden over fullscreen windows.
- Bar widget: click = open ⇄ minimize (opens if closed), middle-click = new game.
- *Shortcut `SUPER + ALT + P` toggles, bound at runtime only if free (OmaLayer's pattern).
- IPC `omarchy-shell omapeg toggle|open|minimize|close|restart|undo|status`.
- State in `$XDG_STATE_HOME/omapeg/state.json`, atomic writes, never written after a
  read error (reviewer lesson from OmaLife). All Text is PlainText.
- *Strings in English, Portuguese when the locale is pt ("Resta 1").
- Theme follows Omarchy colours (accent pegs).

## Non-goals
Leaderboards, network, sound, keyboard play.
