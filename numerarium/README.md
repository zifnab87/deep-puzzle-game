# Numerarium

A two-floor 3D collection game for Godot 4.7. Open [project.godot](project.godot) and double-click [archive.tscn](archive.tscn). Use the 3D workspace to inspect the hall, or press F5 to enter the game.

## Inspect the level before pressing Play

Select **EditorLayers** at the top of the main scene tree. In the Inspector, set **Floor View** to Great Hall, Observatory or Both floors. Hide the roof for a view from above. Architecture, furniture, number stacks, cabinets and the owl each have visibility controls. The 2D workspace shows the HUD or start menu, depending on **Interface View**. The game resets these editing choices when it starts.

Expand **GreatHall** or **Observatory** to select a room, the floor layout, or a compass wall of individual cabinets. Select a cabinet and press **F** over the viewport to frame it. Open an instance with the scene icon next to its name to edit the shared design. Select **Player** and open its scene to inspect the camera and bead table.

| Scene | What you can edit |
| --- | --- |
| [Room](world/room.tscn) | Floor, walls, windows, props, roof and orrery |
| [Cabinet](collections/cabinet.tscn) | Pedestal, frame, crown, signs and family. [Rows](collections/row.tscn) hold [filed numbers](collections/filed_number.tscn). |
| [Floor layout](collections/floor_layout.tscn) | Four aisle origins and the three batches that draw distant books |
| [Number stack](collections/number_stack.tscn) | Copy layers, [cover](collections/number_tile.tscn), glow and resting hit area |
| [Player](player/navigation.tscn) | Camera, guided walks and [counting table](player/counting_table.tscn) |
| [HUD](ui/hud.tscn) and [menu](ui/menu.tscn) | Gameplay overlay and menu buttons |

The editor uses the initial 1,906 stack positions and 3,000 copy counts. Close-up models show the first row of each aisle. The other rows use batched geometry. Cabinets show a few example entries so you can inspect their rows. Previews never load the player's save. At play time, nearby stacks gain individual models and the player's collection determines the cabinet contents.

Scripts use Godot scene-unique names such as `%PlayerCamera` and `%Crown`. Keep those names unique within their owning scene when moving nodes. Each family belongs to one cabinet and one floor. The field guide and collection rules live in [numbers.gd](numbers.gd).

## Your first minute

1. Click **4** in the front row, then the **Squares** cabinet on the right. Your first delivery unlocks the lantern.
2. Press **F** to face the stacks. Open the **Field guide** with **R**, choose **Triangular**, then **Light up this family**. The map and the room now show which triangular numbers still need a copy filed there.
3. Pick one highlighted number. Press **E** to deliver it to the pinned cabinet. You walk over until you unlock express post. You can also choose any cabinet yourself.
4. To learn about any cabinet, right-click its sign. Right-click a number to experiment with its beads. If you have a copy selected, **H** explains one possible home and offers a walk there.

There's no timer, and a wrong guess leaves the entire bag intact. Each successful action consumes just the selected copy and clears the selection. If your bag still has other copies, click a slot, use the wheel or press its number key. A cabinet never searches the bag.

## The collection

There are 3,000 physical copies. The integers 1–1,900 account for 2,994 of them. The other six are π, e, φ, τ, √2 and √3. Each integer starts with exactly one interchangeable copy per qualifying family. For instance, 8 has four copies for Cubes, Powers of 2, Fibonacci and 3-almost primes. Each cabinet only accepts a value once.

All copies of the same value share a fixed spot. Face the corresponding wall and read left to right, from the inner row toward the wall. The two floors share the same bag and progress. Every arrival lights a slot. Larger cabinets display the last 18 arrivals, and the album keeps the full record.

| Floor | Wall | Numbers on the floor | Cabinets |
| --- | --- | --- | --- |
| Great Hall | North | 1–240 | Primes, triangular numbers, squares |
| Great Hall | East | 241–480 | Cubes, pronic numbers, pentagonal numbers |
| Great Hall | South | 481–720 | Powers of 2, Fibonacci numbers, perfect numbers |
| Great Hall | West | 721–960 | Semiprimes, 3-almost primes, abundant numbers |
| Observatory | North | 961–1,200 | Four, five, or six or more prime factors |
| Observatory | East | 1,201–1,440 | Lucas numbers, Catalan numbers, factorials |
| Observatory | South | 1,441–1,680 | Hexagonal numbers, tetrahedral numbers, square pyramidal numbers |
| Observatory | West | 1,681–1,900 and six symbols | Sphenic numbers, highly composite numbers, constants |

The shelves accept numbers from either floor. Prime factors count repetitions unless the rule specifies distinct primes. Proper divisors exclude the number itself. Sequences use distinct positive values, so the two starting ones in Fibonacci give a single slot.

### Permanent shelf positions

File in any order. The largest entry you have placed determines the number of open rows. A rising cabinet adds one row at a time with a chime. In Fibonacci, placing 1, 13 and 5 fills slots 1, 6 and 4. Slots 2, 3 and 5 stay open for 2, 3 and 8. Use **B** for the complete shelf view. Click a filed number there to inspect it.

## Moving and learning

| Input | Effect |
| --- | --- |
| WASD, Shift | Walk, run |
| Right-drag, left or right arrow | Look around or turn. Moving or looking takes over from a guided walk. |
| Ctrl + wheel, + or − | Zoom. A plain wheel zooms when your bag is empty. Press 0 or click the percentage to reset. |
| Click the floor or compass | Walk to that point or wall |
| F, T | Face the stacks, ride the lift |
| Tab | Map. Walk to a cabinet or a dot, or pin a destination |
| C | Album. Type a number, review its recorded families, or find its stack |
| R, L, P | Field guide, lantern, powers |
| Right-click, I | Show prime factors. Right-click again to close. Drag the beads, scroll for group size and press 1–4 to change shapes |
| 1–8 or wheel | Select a carried copy |
| × on a copy | Return just that copy. Put back or Backspace returns the selected one. |
| B | Browse all rows in the current or last cabinet |
| H, E | Get a hint, send the selected copy to your pin |
| Esc | Cancel a walk, close a panel or open the pause menu |
| M, F11 | Toggle music and sound, toggle full screen |

## Help as the collection grows

| Copies filed | Unlock |
| --- | --- |
| 1 | Light up a family from the guide, or enter a number in the lantern to see multiples, divisors or prime factor counts |
| 3 | Longer pickup range |
| 5 | Q walks to the nearest lit stack, or any loose stack with the lantern off |
| 8 | Shift-click lifts a stack up to your bag capacity |
| 12 | Six slots, faster walking and longer filing range |
| 16 | Hold Space to draw in nearby copies. Follows the lantern filter |
| 24 | E can send one selected copy to a pinned destination on either floor without walking |
| 40 | Eight slots |
| 60 | Faster guided walks and double lodestone range |
| 100 | Collect visible copies from anywhere on the same floor |
| 150 | Ctrl-click a stack to send its top copy to the pin. A failed guess leaves it in the bag |
| 250 | G draws one matching copy from across both floors |

The family lantern skips numbers you already carry or have already filed in that family. Other arithmetic filters are useful for experiments. For example, try lighting up divisors of 28 and compare them with the Perfect cabinet rule.

## Saves and checks

Choose **Continue** to resume the autosave. **Menu** or **Esc** opens Save game, Load game, How to play, New game and Save and quit. Use **Graphics** to switch between Quality and Light. Light reduces 3D resolution, turns off shadows and disables multisampling while the HUD stays at full resolution.

Three manual slots store independent snapshots. New Game and Load move the outgoing visit into **Previous**, which you can reopen under Load game. Each switch replaces Previous. A manual slot changes only when you explicitly save to it.

The autosave is `user://numerarium_v3.cfg`. A first visit imports `user://numerarium_v2.cfg` if available and leaves the original intact. The game rebuilds cabinet positions from membership. A snapshot includes your hand, selection, floor, camera pose, zoom, lantern, pinned family, progress, sound and look sensitivity. Tests use isolated data.

Run these from this directory with Godot 4.7 on the path. Create the local `.godot` cache by opening the project first.

```sh
godot --headless --script res://tests/ledger.gd
godot --headless --resolution 1440x810 --script res://tests/tour.gd
godot --audio-driver Dummy --resolution 1440x810 --script res://tests/cabinets.gd
godot --audio-driver Dummy --resolution 1440x810 --script res://tests/visits.gd
godot --audio-driver Dummy --resolution 1440x810 --script res://tests/tour.gd
```

The ledger checks every filing and save restoration. The tour exercises real input, all 24 walks, stack handling, hints and displays, advanced powers and the ending. It seeds the ledger for the long progression skips. The rendered tour also writes test screenshots to the ignored `.godot` directory.

Two optional album discoveries were inspired by Numberphile's [153 and Narcissistic Numbers](https://www.numberphile.com/videos/153-and-narcissistic-numbers) and [1729 and Taxi Cabs](https://www.numberphile.com/videos/1729-and-taxi-cabs).
