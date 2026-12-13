# Understory

A Godot 4.7 field guide to **20 independent 2D platformer mechanics**. Each gets five escalating rooms and a return to the opening location. The return asks for five decisions drawn from the earlier experiments.

Open [project.godot](project.godot) in Godot 4.7 and press **F5**. The main scene is [atlas.tscn](atlas.tscn). The viewer uses local pixel artwork, generated sound and system fonts. No network access or add-ons are needed.

## Watch a mechanic

- **All mechanics** opens the index. Search by number, object, move, title or note. The dropdown groups ideas by design problem. A star saves the whole mechanic.
- The six cards under the stage are rooms in the current study. The two **Mechanic** arrows change studies. Every room works as a separate entry point.
- Each reel shows a wrong attempt, its visible consequence, a rewind over the same poses and the entire corrected route. The top strip over the picture shows the player's input. Its thin progress line measures the current action. An action can contain a held chord or several ordered taps.
- **Failed attempt** starts the reel again. **Solution** skips the mistake. The small numbered buttons jump to individual correct actions. **Auto** continues into the next room after a solved demonstration. It stops at the end of the current study.
- In **The Return**, each correct action names the earlier room that supplied the idea. Select the gold **Learned in** link to watch it. **Return to room** restores the original position, including whether playback was paused.
- **Full walkthrough + notes** shows the rule, the design intent and the whole route. Room headings in the reader start their reels. Notes and bookmarks are local to the current user. **Copy page + notes** puts the study and your notes on the clipboard.

The character is an animated demonstration. Inputs such as **Hold Stitch + Jump Right** describe the proposed game's controls. You control the viewer. The poses, timings and alternate failures are scripted. This is a way to compare concepts before building playable physics, a solver or a real connected map.

## Shortcuts

| Keys | Viewer action |
| --- | --- |
| Left / Right | Previous or next mechanic |
| Up / Down or 1–6 | Change room |
| Space / Home | Pause or resume / restart from the mistake |
| V | Start the solution |
| Comma / period | Previous or next solution input |
| Tab or slash | Open the index |
| Page Up / Page Down | Turn an index page |
| R / F | Shuffle unseen mechanics / toggle bookmark |
| N / Esc | Read walkthrough / close overlay |
| A / M | Auto advance / optional sound |
| F11 | Switch fullscreen |

## Reading and extending it

- [Design guide](DESIGN.md) compares the twenty ideas, their limits, the late discoveries and a test for each one.
- [Research notes](RESEARCH.md) give the sources, what I took from each and how those observations changed the room designs.
- [The theatre](art/theatre.tscn) has a static landscape and an animated actor layer inside a 300 × 160 viewport. [The main script](atlas.gd) owns playback, seeking, bookmarks and the links between discoveries. [The library](ui/library.tscn) owns the reader, notes and search.
- [The catalogue](fieldbook/catalogue.gd) pairs the animation files with JSON by name. Each family has one data file and one drawing script with the same base name. For example, edit [thread.json](fieldbook/thread.json) for the action text and [thread.gd](art/plays/thread.gd) for the animation. [The stage](art/stage.gd) sets the display order and loads one performer at a time. If exporting, include `fieldbook/*.json` in the export preset's non-resource files.
- Each room defines a one-based `at` decision where the mistake occurs. The `from` links on the return use zero-based room indices. The optional time windows in [the performer](art/performer.gd) are functions of one normalised playhead. Reversing or dragging the playhead recomputes the world pose directly.
- Local settings use `user://understory_mechanics.cfg`. Tests and preview capture leave the user's saved state alone.

## Verification

Run the following inside this folder with the Godot console executable on your path.

```sh
godot --headless --script res://tests/probe.gd -- 0 20 full
godot --audio-driver Dummy --resolution 1440x860 --script res://tests/probe.gd -- 0 20 full samples
```

The first pass checks the catalogue, all input jumps, source links, failure and solution states, filters, navigation and playback endpoints. The second runs the same test using the renderer and writes review sheets under `.godot/`. Optional [capture.gd](tests/capture.gd) writes a silent 24 fps Motion JPEG stream of The Red Thread into the editor cache. Visual checks complement the scripted assertions. They cannot establish puzzle difficulty or prove a unique solution.
