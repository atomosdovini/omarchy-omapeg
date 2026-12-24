<p align="center"><img src="docs/media/logo.png" width="96" alt="OmaPeg logo"></p>

<h1 align="center">OmaPeg</h1>

<p align="center"><b>A round of peg solitaire, right on your desktop.</b><br>
Peg solitaire for <a href="https://omarchy.org">Omarchy</a>. A small board floats above your windows, folds into a slim tab on the screen edge, and remembers your game.</p>

<p align="center"><a href="https://atomosdovini.github.io/omarchy-omapeg/"><b>Website and playable demo</b></a> · <a href="README.pt-BR.md">Leia em português</a></p>

<p align="center"><img src="docs/media/demo.gif" alt="Pegs jump with a click or a drag, the minimize button folds the board into a tab on the screen edge, hovering the tab shows the pegs left, a click brings the board back, right-click undoes"></p>

```sh
omarchy plugin add https://github.com/atomosdovini/omarchy-omapeg --enable
```

Press `SUPER + ALT + P`, or click the plus of pegs in your bar.

Needs Omarchy 4.6 or later. No extra packages.

## How to play

Jump a peg over a neighbour (up, down, left or right) into the empty hole behind it. The peg you jump over is removed. Keep going until no move is left. One peg left is a win. One peg left **in the centre** is a perfect game.

- **Click** a peg: the holes it can land in pulse. Click one of them.
- Or **drag** the peg there.
- **Right-click** anywhere on the board to undo. You can undo all the way back.

## Made to stay out of the way

- **Always on top, never in the way.** The board is drawn on the shell's own layer, not as a window. It never takes the keyboard, it does not show up in alt-tab, and it never gets tiled. Only the board itself takes clicks; around it, your windows work as usual.
- **Minimize to the edge.** The `–` button (or a double-click on the title) folds the board into a slim tab on the nearest side of the screen. Hover it to see how many pegs are left, click it to come back.
- **Close it completely.** `⋯ → Close` hides everything. The bar widget or `SUPER + ALT + P` brings it back.
- **It remembers.** Your board, every move (for undo), whether it was open, minimized or closed, its position and size are all saved. Restart the shell or the computer and it's exactly where you left it.
- **Drag it anywhere** by the title. It snaps to the screen edges.
- **Hides over fullscreen** windows, so videos and games stay clean.

<p align="center">
<img src="docs/media/shot-play.png" width="49%" alt="A game in progress: the chosen peg and the hole it can land in">
<img src="docs/media/shot-perfect.png" width="49%" alt="A perfect game: one peg left, in the centre">
</p>
<p align="center">
<img src="docs/media/shot-menu.png" width="49%" alt="The ⋯ menu: undo, new game, board, size, minimize, close">
<img src="docs/media/shot-light.png" width="49%" alt="A light theme, in Portuguese">
</p>

## The ⋯ menu

| Item | What it does |
|---|---|
| Undo | Take back the last move |
| New game | Start over on the same board |
| Board | **English** (33 holes, the classic cross) or **European** (37 holes, harder) |
| Size | S, M or L |
| Minimize | Fold into the edge tab |
| Close | Hide the game until you open it again |

The header shows how many pegs are left. Under the board you get your stats: games finished, games won, and your best result.

## Bar widget and shortcut

| | |
|---|---|
| Click the bar widget | Open the board, or minimize it if it's open |
| Middle-click the bar widget | New game |
| `SUPER + ALT + P` | Open or minimize |

The middle of the widget's plus fills in when the game is over.

OmaPeg binds `SUPER + ALT + P` while it runs, and only if the key is free. If you already use it, OmaPeg leaves it alone and logs that. It never edits your Hyprland config.

## Follows your theme and language

The board uses your Omarchy theme's colours and font: the pegs are your accent colour, on dark and light themes alike. If your Omarchy language is Portuguese, the game is called **Resta 1** and speaks Portuguese.

## Scripts

```sh
omarchy-shell omapeg toggle      # also: open, minimize, close
omarchy-shell omapeg restart     # new game
omarchy-shell omapeg undo
omarchy-shell omapeg board european
omarchy-shell omapeg size l      # s | m | l
omarchy-shell omapeg status      # JSON: view, pegs left, moves, stats
```

## Your data

One small file, `~/.local/state/omapeg/state.json`, written atomically. If it ever gets damaged, OmaPeg moves it aside (to `state.json.bad-<time>`) and starts a fresh board. It never overwrites a file it couldn't read. No network, no accounts, no telemetry.

## Remove

```sh
omarchy plugin remove io.github.atomosdovini.omapeg
rm -rf ~/.local/state/omapeg     # optional: your saved game and stats
```

## License

MIT. See [LICENSE](LICENSE). Made by [atomosdovini](https://github.com/atomosdovini), who also made [OmaLayer](https://github.com/atomosdovini/omarchy-omalayer) and [OmaLife](https://github.com/atomosdovini/omarchy-omalife).
