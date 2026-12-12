# Second Look

A 28-room, first-person 3D puzzle gallery. The night shift is yours. Change a display, test what you see, and notice what stayed the same.

Open [project.godot](project.godot) in Godot 4.7.2 and press **F5**. No downloads or plugins are required. The camera moves through the gallery for you. Each exhibit waits for you to experiment.

## Playing

Hover over the objects on the counter and follow the brief in the upper left. Drag to preview a change, then release to apply it. Click to operate a switch or pick a tile. Many objects also accept a single click as an alternative to dragging.

A chime and an open door mean the exhibit is solved. Try **holding C** or holding the comparison button before you move on. Watch which part changes. The effect can be subtle, and you can solve every room even if you never experience the illusion.

| Control | Action |
| --- | --- |
| Left mouse | Handle an object or click a control |
| Right drag, A/D or left/right | Lean to inspect the exhibit. Release to centre the view |
| Mouse wheel | Zoom in or out |
| Right click or Esc | Cancel a drag or selection |
| Z / R / H | Undo, restart the room, or toggle a hint |
| Hold C | Compare after a solve, or inspect the grid in room six |
| Enter, Space, door, or gold button | Enter the next room after solving |
| Tab | Browse unlocked rooms |
| M / F11 | Sound or fullscreen |

Progress, first-visit discoveries and audio preference are stored in `user://second_look.cfg`. Starting the game resumes at the first unsolved room. After the tour, the room list opens for replay. Choose **Rooms → Notes** to reread the explanation of your first solve, including choices made in that visit. Replays preserve that note. Unfinished experiments reset between visits.

## Playthrough test

Run this from the repository root with Godot on PATH.

~~~sh
godot --headless --path second-look --script res://tests/choices.gd
godot --headless --path second-look --script res://tests/tour.gd
~~~

The first test covers 172 alternative paths, including all bed ratings, purchases and final prize placements. The tour uses the scene's projected mouse targets and an isolated session. Run it without `--headless` to capture the rooms under the ignored `.godot/` directory and exercise the onscreen next-room button.

[Exhibit design and reading notes](NOTES.md) contain spoilers.
