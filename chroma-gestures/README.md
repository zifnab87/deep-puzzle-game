# Chroma Canon Gestures

Open [project.godot](project.godot) in Godot 4.7.2 and press **F5**. Materials opens first. Press **G** to switch between Materials and Gestures. Each mode saves completed rooms separately. The original Chroma Canon project is independent.

## Materials

The workshop has 24 rooms across eight chapters. Drag a loose piece to move it. Tap to turn it clockwise around its gold stud. Hover over any object for its properties. Stitches and bolts show where a piece is attached to the board.

Fit every piece in the gold frame and match the marks and gaps on the right. Tools stay on the bench. Dragging previews the result. A red outline shows a blocked move. Experiment freely and undo as often as you like.

| Action | Control |
| --- | --- |
| Reach a lower layer | Hold Shift while picking it up |
| Cancel a drag | Right click or Esc |
| Undo | Right click or Z |
| Restart the room | R |
| Get a clue | H |
| Listen to the target, then advance after solving | Space |
| Browse rooms | Tab |
| Toggle audio or fullscreen | M or F11 |

Materials saves progress in `user://materials.cfg`.

## Gestures

Press **G** to enter the 16 original gesture lessons. These use `user://gesture_journey.cfg`.

Draw on the left board with the left mouse button. Follow the moving gold dot to learn a sign. Check the preview before releasing. Match the shape, gaps and engraved marks on the right within the move limit. Tile color is decorative.

Each room teaches or combines gestures. The bottom row lists the signs in play. When Split is available, you have one cut. Undoing that cut restores it. A match completes the room automatically.

| Action | Control |
| --- | --- |
| Replay a trail for the next move | H |
| Clear selection or undo | Right click or Z |
| Restart the room | R |
| Revisit unlocked rooms | Tab |
| Continue after solving | Click Next or press Space |
| Toggle sound or fullscreen | M or F11 |

The game saves completed rooms. An unfinished room restarts with its original pieces when you reopen it.

## Verification

From the repository root, run these with Godot on PATH. The tests use isolated progress.

~~~sh
godot --headless --path chroma-gestures --script res://tests/bench.gd
godot --headless --path chroma-gestures --script res://tests/materials.gd
godot --headless --path chroma-gestures --script res://tests/play.gd
~~~

The first two check the material rules and mouse playthroughs of the workshop. The last traces each lesson's gestures using simulated input.
