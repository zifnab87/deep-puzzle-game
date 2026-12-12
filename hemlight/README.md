# Hemlight

A short pixel-art exploration platformer in ten rooms. Start at the great bell. Find the spindle in the west and follow the rain east. Three lanterns can wake the harbor.

Open [project.godot](project.godot) in Godot 4.7.2 and press F5. The main scene is [night.tscn](night.tscn). The game needs no external assets, plugins or network access.

| Key | Action |
| --- | --- |
| A / D or left / right | Run |
| Space or Z | Jump. Hold for a higher arc |
| Up, W, E or Enter | Use an arch, chime or lantern |
| X | Cast silk after finding the spindle |
| Down or S | Drop through silk |
| R | Retry from the entrance |
| B | Return to Bell Harbor |
| Tab / H | Map / notes |
| M / F11 | Sound / fullscreen |

Discoveries save automatically in Godot's user directory as `night.cfg`. Starting again places you at the harbor. A current jump, silk placement and unfinished tune last only for the session.

[Research and footage](RESEARCH.md) · [Design decisions](DESIGN.md) · [Full spoilers](SECRETS.md)

Run `godot --headless --path hemlight --script res://tests/run_night.gd` from the repository root with Godot on PATH. The test drives movement, item collection, room transitions, credits, moon letters and the final hidden reward without reading or writing player progress.
