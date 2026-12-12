# Unspooled

A 2D pixel-art puzzle platformer about a courier who can straighten a garden.

Open [project.godot](project.godot) in Godot 4.7 and press **F5**. No downloads or plug-ins are needed. The game starts in the first garden. Land on the islands with gold moths to wake the arch, then stand at the arch and press **W**.

## How to play

| Input | Action |
| --- | --- |
| A / D or left / right | Run. You can steer in the air. |
| Space or X | Jump. A running jump clears one gap on the thread. |
| E or Shift | Unfold the grove into a straight thread, or fold it back. Stand on a stone island first. |
| S or down | Drop through a platform in the grove. |
| W or up | Enter an open arch or turn a brass wheel. |
| Tab | Pause and compare the grove with the thread. Hover over either view to match positions. |
| H | Toggle a hint that follows your position and collected moths. |
| Z / R | Undo a move / restart the current garden. |
| Esc | Choose a room or resume. |
| M / F11 | Toggle sound / fullscreen. |

Falling returns you to the last island. Undo also restores the previous shape, moths and wheel orientation. Re-entering a garden starts a fresh attempt. Completed rooms and petals brought through the arch are saved in `user://grove_v1.cfg`.

Each of the 12 main gardens has an optional pink moon petal. Finish the main route and bring home at least six petals to open a thirteenth garden in the room menu.

## Why the islands move

The game uses finite [Hilbert curve traversals](https://people.math.sc.edu/Burkardt/f_src/hilbert_curve/hilbert_curve.html). Each larger path links four smaller copies. The end copies are reflected so the path steps between neighbouring grid cells and visits every cell once. You can see this construction in [the recursive description by Bos and Haverkort](https://drops.dagstuhl.de/storage/00lipics/lipics-vol034-socg2015/LIPIcs.SOCG.2015.812/LIPIcs.SOCG.2015.812.pdf).

In the grove you can jump between islands whose numbers are far apart. On the thread, the number determines the horizontal position, and empty cells become gaps. A wheel turns the path around the fixed grove, giving each island a new number. Watch what happens to your neighbours on the thread.

## Development

- [world.gd](world.gd) defines the rooms, recursively constructs the four orientations, and searches for hints.
- [walker.gd](walker.gd) handles continuous motion, one-way platforms, jump buffering, folding, and undo. Hints use a conservative set of moves, so an improvised diagonal jump may also work.
- [sky.gd](sky.gd), [atelier.gd](atelier.gd) and [islands.gd](islands.gd) draw the scenery, moving path and courier. [music.gd](music.gd) synthesizes the chimes.
- [game.gd](game.gd) and [hud.gd](hud.gd) handle input, progress and the map.

From this directory, with Godot on your PATH, run the checks with the following commands.

```sh
godot --headless --path . --script res://tests/routes.gd
godot --headless --path . --script res://tests/tour.gd
```

The route test verifies coverage and adjacency, then plays two routes per garden using the same physics as the game. One route explicitly requires the moon petal. The tour checks controls, the first exit, map inspection, camera framing, wheel rotation and bonus access. Run the tour without `--headless` to capture screenshots under `.godot/`. Neither test writes player progress.
