# Changelog

## 0.1.0 (2026-12-24)

First release.

- Peg solitaire on the desktop: a small board drawn on the shell's own layer, above your windows. It never takes the keyboard, is not a window, and only the board takes clicks.
- Click a peg and then where it lands, or drag it. The holes it can reach pulse. Right-click undoes, all the way back.
- English (33) and European (37) boards, both solvable from their starting hole. One peg left is a win; one in the centre is perfect.
- Minimize into a slim tab on the nearest screen edge (hover: pegs left; click: back). Close hides it until the bar widget or `SUPER + ALT + P` opens it again.
- Remembers the board, the moves, open/minimized/closed, position and size across restarts. Saved atomically to `~/.local/state/omapeg/state.json`; a damaged file is moved aside, never overwritten.
- Drag by the title, snaps to the edges. Sizes S, M, L. Hides over fullscreen windows.
- Stats: games finished, wins, perfect games, best result.
- Follows the Omarchy theme; Portuguese ("Resta 1") when the Omarchy language is Portuguese.
- Bar widget (click: open or minimize; middle-click: new game) and `omarchy-shell omapeg` commands.
