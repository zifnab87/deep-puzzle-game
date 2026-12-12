# Hemlight | Design rationale

Spoilers ahead. The first prototype had the player drawing loops on a board. It lost the physical discovery central to the brief. The shipped project puts all puzzle inputs in the platformer. The map only records what the player saw.

## SCAMPER

| Prompt | Choice | What the player can infer |
| --- | --- | --- |
| Substitute | Replace a consumable double jump with a horizontal floor at the player's feet. | A jump can make a place to stand later. |
| Combine | Use the same height for collision, circuit power and reflection. | Casting for a door also changes the return route. |
| Adapt | Give the moving character a counterpart across a line of symmetry. | A wall can separate two positions without blocking the fold. |
| Modify | Turn a jump's apex into an adjustable architectural measurement. | Early and late casts can reach different places from the same stone. |
| Put to another use | Keep the thread's height across a doorway with Shift. | A ledge in one room supplies a missing elevation elsewhere. |
| Eliminate | Remove the requirement to own the glass before using the fold. | The glass teaches and previews an action available from the beginning. |
| Reverse | Change the task from climbing to falling below a high thread. | Falling farther puts the reflected player higher. |

## Physical rules

A full jump rises about 53 pixels. A release cuts the ascent. A small input buffer and coyote time soften the edge of a jump. Airborne casting spends the spindle charge. Stone restores it. Silk supports downward landings only. Thin gold guides mark the powered heights and nearby casts snap to them.

The character is 14 pixels tall. Reflecting the center across a thread at height S sends feet at y to 2S − y + 14. Vertical speed reverses. A destination inside stone fails safely. The glass shows the destination in blue and blocked positions in red. Reflection can move through solid material because only the destination needs to fit.

## Progression

The nursery tests ordinary movement. Willow Steps reuses an earlier gap as a vertical route. Long Rain turns the apex into a circuit. The estuary supplies a pre-existing thread so folding can be learned separately from casting. The hollow mast requires leaving a useful thread behind and dropping under a low obstruction. Inside the bell adds a second cast after reaching stone.

The first credits describe a spatial ordering. The moon letters survive on the map, so interpreting the bells does not depend on hearing. A later clue teaches thread transport. Every room uses the same coordinate system. The highest rings in the harbor are beyond a local jump even from the upper arch.

## Scope

This is a compact, deterministic game. The two main branches meet at the harbor. Room geometry, mechanisms, and access are authored individually. Repeated masonry and skyline motifs share a renderer. The tests demonstrate reachability and persistence boundaries. Fresh-player difficulty and clue readability still need human playtesting.
