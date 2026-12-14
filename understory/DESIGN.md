# What the player can find out

This file contains puzzle solutions.

## First contact

The most instructive failure in the opening room takes two keystrokes. D moves the traveller. D again makes the traveller lean and stop. No time passes. Moving the moth right opens the nearest green leaf. Putting it directly over that leaf closes it again. The contrast is visible without having to fall in the water.

Two different plans work because adjacent light, including light from above, supports the leaf. The short answer is **D → D → D D**, where → is the right arrow. An alternative is **↑ → → D D → D D**. The second uses a parallel flight over open water. The next layout stretches the crossing and the third bends it.

## The loose end

The high leaf at the start has no role on the way to the white flower. A red pin and an interrupted line invite a return. H calls attention to the pin, and a moth and a coin indicate two bodies. The old bobbin can occupy the moth's tile. This is available on a clean save.

| Keys in 02, room 1 | Reason to try it | Result |
| --- | --- | --- |
| W, X, S | The high leaf bears the same pin the traveller holds while sewing. | The start of the seam stays on the high leaf. |
| ↑, X | The moth can go where a person would lose their footing. | Wings and brass overlap when the bobbin starts its trip. |
| Space | The traveller is still below the pin, in a straight line. | A second bank unfolds above the first. |
| →, W | Light the high green leaf from beside it. | The traveller returns to the upper path. |
| D, D | Look at the hollow centre of the pink leaf. | The moth's shadow opens pink. Its fringe opens green at the same time. |
| →, →, D, D | The second pink leaf has the same hollow centre. | The rose is reachable. |

Press J to see this route through the ordinary input system. Stop with P and step with N, or make a different move. A pluck without brass leaves the seam closed. Undo the pluck and the secret bank disappears again.

## Designing a study

The character and moth have separate positions. Each accepted action advances the world one beat. An opening admits the next step. A traveller already on a tile keeps their footing if the surface retracts. That distinction makes it possible to move a shadow, a cloud or a counterweight out from under yourself. Walking, steering, waiting, plucking and recording all use the same clock.

The first three layouts present a rule, try a change to it and ask for another application. Some are small movement exercises. For instance, the shell in 25 travels one step toward the moth at a time. Crossing in a straight line tests distance. The rock in the next layout forces a turn. In 30 the direction of rotation is fixed. A stone previously treated as part of the scenery becomes transport.

The second half combines two rooms on one board. The traveller, moth, bobbin and remembered strokes persist across the join. The far garden's clock starts on its shore, so it cannot waste a ferry cycle while the player is still solving the near bank.

* **4**. The string must pass through both cups. A longer line that crosses them also works.
* **5**. Both ends of the crossing need the bobbin on the pin. A one-beat visit strands you halfway. Record a wait there to make a repeating seam.
* **6**. Each shore has half a flight inscription. Arrow presses leave corresponding marks. A player can experiment to learn the alphabet in 45 or read the joins directly. The strokes can be entered anywhere and even before arriving at the join.

Clearing a room is based on position. Demonstration strings live in the catalogue. The simulation never consults them or compares a player to an expected move. A demo only supplies one possible set of inputs. The film archive is separate.

## Authoring and checking

The text in [beds.txt](fieldbook/beds.txt) groups three maps under each study header. Maps occupy five columns and one, three or five rows, centred vertically. A dot is ground, a dash is water, a hash is rock. Lowercase markers have footing. Uppercase markers hang above the ground. An equals sign asks the study's rule whether the tile admits a step. Each header links to three partner studies by their displayed number.

Demonstration notation uses lowercase wasd for the traveller, uppercase UDLR for the moth, p for Space, c for recall, x for the thread and e for waiting. These are internal symbols. Players see the physical keys. The state includes footfalls, orbit positions, trails, recordings, active lamps and gate changes so the player can undo an experiment.

When tuning a room, watch a new player without giving them the route. Ask what they expect before a move, which visible change explained a mistake and whether they can reuse the idea elsewhere. Automated route checks cannot establish any of these.
