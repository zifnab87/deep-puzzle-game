# Hushshell

A short Godot 4.7.2 exploration game inside a sleeping insect. Four connected chambers, each with a surface and a deeper cut through the same anatomy. The main scene is [main.tscn](main.tscn). Open [project.godot](project.godot), wait for import and press **F5**. No external runtime, online service or MCP server is needed to play.

Start with a tap and watch the moth. The two middle chambers can be explored in either order. The reflection is optional.

| Action | Controls |
| --- | --- |
| Move and jump | A / D or arrows, Space or Z |
| Drop through a thin shelf | S + Space |
| Knock, or hold to listen through the shell | Left mouse button, or Shift + arrows to aim and X to knock |
| Change depth | E, Q or mouse wheel |
| Use a shaft or enter the awakened heart | W or Up |
| Watch a moving reflection | Hold H or right mouse |
| Open the map and preview its other depth | Tab, then hold E |
| Reset the chamber | R |
| Menu, sound, low effects, fullscreen | Escape, M, F2, F11 |

Progress saves on room changes and discoveries. The menu offers a two-second hold on N to clear it. The game uses a 384 × 216 viewport, integer scaling, a 60 FPS cap and the Compatibility renderer.

## Find your way through the project

| Change | Start here |
| --- | --- |
| World layout and signal wiring | [main.tscn](main.tscn) |
| State changes, camera transitions and input | [game.gd](game.gd) |
| Edit a room using Godot's tile brush | [Ear](rooms/ear.tscn), [Bells](rooms/bells.tscn), [Throat](rooms/throat.tscn), [Sleeper](rooms/sleeper.tscn) |
| Shared terrain tiles | [Skin](tiles/skin.tres) and [Marrow](tiles/marrow.tres) |
| Map, layer rendering and spawn heights | [world/body.gd](world/body.gd) |
| Player physics | [player/hare.tscn](player/hare.tscn) and [movement.gd](player/movement.gd) |
| Moth and beetle behavior | [creatures](creatures/) |
| Pressure, light and darkness | [puzzles/organs.gd](puzzles/organs.gd) |
| Pixel characters, scenery and lens | [rendering](rendering/) |
| Map, controls and animated hints | [interface/overlay.gd](interface/overlay.gd) |
| Synthesized music and effects | [audio/music.gd](audio/music.gd) |
| Saving | [world/progress.gd](world/progress.gd) |

The two TileMapLayer nodes per chamber use 8 × 8 cells. Toggle their visibility while editing. Their collision layers are separate. At startup the game caches two 768 × 432 views for the moving window and map. Restart the game to see tile edits.

**Authoring caution.** [tools/bake.tscn](tools/bake.tscn) regenerates both TileSets and all four room scenes from [the text sketches](rooms/layouts/) and overwrites hand edits to those scenes. Only run it when intentionally rebuilding the terrain. The symbols #, =, ^, the colon symbol, + and * denote marrow, solid lip, pass-through shelf, wall, nerve and shoots. A dot means empty. The checked-in scenes are ready to play.

## Checks and design

Run [tools/rehearsal.tscn](tools/rehearsal.tscn) with F6 in a debug build. It ignores the player save, writes inspection captures under the ignored .godot directory and prints a PASS line when complete. It checks the tile floor, a walk and jump between chambers, links, depth changes, puzzle states and negative cases. Stop the review with F8.

The optional [editor bridge](addons/rain_bridge/) responds only to the project-local status, play, stop, scan and capture commands in [godot-bridge.ps1](godot-bridge.ps1). It does not listen on a network port.

[Game direction](GAME_DIRECTION.md) · [Research and spoilers](docs/DISCOVERIES.md) · [Art notes](docs/ART.md)
