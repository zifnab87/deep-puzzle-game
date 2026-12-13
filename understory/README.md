# Understory

A Godot 4.7 field guide to **51 connected 2D mechanics**. The Red Thread opens the collection, followed by 50 new studies with six rooms each. There are 306 demonstrations, 100 links to other studies and one drawing puzzle you can solve in the viewer.

Open [project.godot](project.godot) in Godot 4.7 and press **F5**. The main scene is [atlas.tscn](atlas.tscn). The viewer uses local pixel artwork, generated sound and system fonts. No network access or add-ons are needed.

## Where to start

Press **Tab**, type a number and press **Enter**. Try **02 The Hanging Sun** for a tool that works on living things and paper, **27 The Unfinished Save** for a route that separates a flag from its checkpoint, or **28 The Stray Tack** for a pointer that can grab the next room. In rooms four and five, select **Pair with** to see where a borrowed rule was taught. Follow **Back** to resume the same moment. Press **N** for the reverse links under *Where this rule returns*.

**An experiment with the viewer itself** starts at study **47**. Look for an extra gold glint in the first or last room. Hold the right mouse button over it. Four studies share a frame of reference. In **51**, try the same gesture in the last room and draw what you have learned. You can try it immediately on a clean save.

## Watch a mechanic

- **All mechanics** opens the index. Search by number, object, move, title or note. The dropdown groups ideas by design problem. A star saves the whole mechanic.
- The six cards under the stage are rooms in the current study. The two **Mechanic** arrows change studies. Every room works as a separate entry point.
- Each reel shows a wrong attempt, its visible consequence, a rewind over the same poses and the entire corrected route. The top strip over the picture shows the player's input. Its thin progress line measures the current action. An action can contain a held chord or several ordered taps.
- **Failed attempt** starts the reel again. **Solution** skips the mistake. The small numbered buttons jump to individual correct actions. **Auto** continues into the next room after a solved demonstration. It stops at the end of the current study.
- In **The Return**, each correct action names the earlier room that supplied the idea. Select the gold **Learned in** link to watch it. **Return to room** restores the original position, including whether playback was paused.
- **Full walkthrough + notes** shows the rule, the design intent and the whole route. Room headings in the reader start their reels. Notes and bookmarks are local to the current user. **Copy page + notes** puts the study and your notes on the clipboard.

Outside the hidden drawing puzzle you are watching an animated demonstration. Inputs such as **Hold Stitch + Jump Right** describe the proposed game's controls. You control the viewer. The poses, timings and alternate failures are scripted. This is a way to compare concepts before building playable physics, a solver or a real connected map.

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

- [Design guide](DESIGN.md) indexes all 51 studies and connects the experiments into longer routes. It contains spoilers.
- [Research notes](RESEARCH.md) give the sources, what I took from each and how those observations changed the room designs.
- [The theatre](art/theatre.tscn) has a static landscape and an animated actor layer inside a 300 × 160 viewport. [The main script](atlas.gd) owns playback, seeking, bookmarks and the links between discoveries. [The library](ui/library.tscn) owns the reader, notes and search.
- [The catalogue](fieldbook/catalogue.gd) follows [the reading order](fieldbook/order.json). Red Thread retains its original [fieldbook](fieldbook/thread.json) and [distance-based performance](art/plays/thread.gd). [The stage](art/stage.gd) uses [the shared performer](art/plays/study.gd) for the other entries. It draws each object from its authored motion and a distinct effect for each tool. Include `fieldbook/*.json` as non-resource files when exporting.
- In [dew.json](fieldbook/dew.json), each `stage` has a traveller, a tool and a list of props. The first prop is the receiver. Each `route` and `miss` lists the opening position followed by one destination per input, in 300 × 160 viewport coordinates. The two paths agree up to the one-based `at` decision. The performer interpolates directly from the playhead so seeking or rewinding needs no simulation history.
- A `link` holds a partner slug and a **zero-based** room number. The five `from` values on a return refer to rooms in the same study. [The optional drawing puzzle](art/road.gd) evaluates a stroke as it is drawn. No save flags or ordered visits are required.
- Local notes, stars and settings stay in `user://understory_mechanics.cfg`. New bookmarks and notes are keyed by slug. On the first load Red Thread carries over from the old catalogue. The old section stays in the file so removed entries never lend their notes to new ones.

## Verification

Run the following inside this folder with the Godot console executable on your path.

```sh
godot --headless --script res://tests/probe.gd -- 0 51 full
godot --audio-driver Dummy --resolution 1440x860 --script res://tests/probe.gd -- 0 51 full samples
```

The first pass checks the catalogue, all input jumps, source links, failure and solution states, filters, navigation, playback endpoints, the 100 bidirectional lesson links, matching setup poses, the four fragments and a correct and incorrect drawing. The second runs the same test using the renderer and writes review sheets under `.godot/`. Optional [capture.gd](tests/capture.gd) writes a silent 24 fps Motion JPEG stream of The Red Thread into the editor cache. Visual checks complement the scripted assertions. They cannot establish puzzle difficulty or prove a unique solution.
