# Understory

Open [project.godot](project.godot) in Godot 4.7 and press **F5**. The first screen is **02 The Lantern Reef**. A traveller in a cream hood and a gold moth start on the left. Reach the white flower. You can take as long as you like between moves.

Try walking right twice. The second step stops at water. Move the moth one step right and watch the leaves on either side of it. Try the blocked step again.

## Play, inspect, demonstrate

| Input | Effect |
| --- | --- |
| W A S D | Walk one tile. Hold a direction to repeat. |
| Arrow keys | Fly the moth independently. It can cross water. |
| Space | Pluck. The string runs along a row, column or diagonal. Some objects respond to the moth itself. |
| C | Call the moth back to your hood. |
| X | Pin red thread. Press again to send a brass bobbin along your recorded route. A closed seam repeats. |
| E | Wait one beat. A wait can be recorded. |
| U or Backspace / R | Undo an action / restart the room. A blocked move costs no beat. |
| H | Cycle through a clue, the underlying rule and unaided play. |
| V | Show a solution from the beginning. Press V again or play a move to take over. |
| P / N | Pause or resume / advance the demonstration one input. U rewinds a paused demonstration. |
| J | In 02, room 1, demonstrate a second exit. This is a spoiler. |
| Tab | Find a study by number or name. Use arrows and Enter to choose. |
| [ and ] / 1–6 | Change study / go directly to a room. |
| Enter / M / F1 | Continue / toggle sound / show help. |
| T | Open or leave the original Red Thread films. Use 1–6 to change reels and H to compare the mistake. |

You can also click the action buttons on the right, including both rows of directions. No mouse aim, chords or real-time inputs are required. The lit button shows the most recent action. In a demonstration the bottom line shows the next inputs.

## What to try

* **01 The Red Thread** introduces recording. Try waiting on a plate and leaving it for the bobbin.
* **02 The Lantern Reef** has an optional rose. Look for an oddly placed leaf with a red pin and a hairline seam. The ordinary exit is available throughout.
* **12 The Balancing Act**, room 2, asks for three simultaneous bodies. You control two.
* **30 The Hinge**, rooms 1–3, lets you stand on the object you have been rotating.
* **42 Ghost Loom** combines the reflection introduced in 15 with a route you walked in 01.
* **45 Moth Script** lets you write the marks that recur over the sixth crossings. Try single flights before asking for the decoded hint.

The collection contains Red Thread and 50 other mechanics. Each has three small authored layouts and three linked rooms that pair those layouts with another study. All 306 crossings are available from the start. The later rooms share three ways of joining the shores. This is a collection of playable puzzle studies. Progress tracks personal clears and the rose in `user://crossings.cfg`. A demo or takeover run leaves the clear unclaimed. R starts a clean attempt.

## Development

[Design and examples](DESIGN.md) · [Research notes](RESEARCH.md) · [Room definitions](fieldbook/beds.txt) · [Simulation](game/garden.gd)

Run from this directory with Godot 4.7 on the path.

```sh
godot --headless --editor --quit
godot --headless --script tests/probe.gd
godot --headless --fixed-fps 60 --script tests/controls.gd
```

The first suite checks the routes, rejected hypotheses, an alternative route and exact undo. The second runs the launch scene, sends keyboard events, checks a clickable control and plays each demonstration. The optional graphical command `godot --script tests/capture.gd` records the first crossing and its secret in the editor cache. All art and sounds are local. When creating an export preset, include `*.txt, *.json` in the non-resource file filters.
