# Hushshell • 100 discoveries reconsidered

**Spoilers for all four references and Hushshell.** The middle column records the original research. The right column is a design judgement or a proposed experiment. [GAME_DIRECTION.md](../GAME_DIRECTION.md) describes the small set selected for the game.

## What changed after reviewing footage

I looked at sections of two video essays and their captions. [The Game Overanalyser, 1m13s](https://www.youtube.com/watch?v=zsZH_dV2yk0&t=73s) separates knowledge checks from execution challenges. A player who understands how to park a beetle should have time to do so. [Game Maker’s Toolkit, 4m13s](https://www.youtube.com/watch?v=ilnq1ZNmhoM&t=253s) discusses how quickly open questions accumulate. Its [later discussion of knowledge as a key](https://www.youtube.com/watch?v=ilnq1ZNmhoM&t=943s) suggests a stronger test. A player must be able to use an insight deliberately in a different context.

[Thinky Games on knowledge gates](https://thinkygames.com/features/metroidbrainia-an-in-depth-exploration-of-knowledge-gated-games/) distinguishes rules that transfer to new situations from facts specific to one lock. [Alex Beachum’s GDC slides](https://media.gdcvault.com/GDC%2B2021/beachum_gdc_2021%281%29.pdf#page=15) tie exploration to the desire to answer a question. The first prototype overvalued combinations of symbols. The revision asks what property of a living thing the player can predict.

| Visual study | Decision for this slice |
| --- | --- |
| [Animal Well trailer and gallery](https://store.steampowered.com/app/813230/ANIMAL_WELL/) • tiny moving subjects against strong terrain silhouettes | Keep the hare white, its scarf red and the distant cavities dark. |
| [Tunic trailer and gallery](https://store.steampowered.com/app/553420/TUNIC/) • waterways and a windmill connect paths in one vista | Each chamber gets a single landmark that survives a depth change. |
| [FEZ launch trailer](https://www.youtube.com/watch?v=lrEsNI0aCPk) and [gallery](https://store.steampowered.com/app/224760/FEZ/) • surfaces wrap around familiar structures | Keep the horizontal coordinate fixed as the player enters the anatomy. |
| [MONOMOON footage and screenshots](https://store.steampowered.com/app/3285880/MONOMOON/) • a small point of light and a separately moving body | The same tap guides a moth, reveals a layer when held and stops projecting when released. |

The distinction matters in the implementation. A membrane that remembers an awakened organ is a **state gate**. Knowing how to share light, leave an animal in place, or use darkness is a **knowledge gate**. The first room has a persistent state change. The optional spiral can be discovered on a clean save. Revisiting the opening tests whether an observation changes how the player explores.

## Animal Well

The [disc](https://animalwell.wiki.gg/wiki/Frisbee), [mock disc](https://animalwell.wiki.gg/wiki/Mock_Disk), [bubble wand](https://animalwell.wiki.gg/wiki/Wand) and [other tools](https://gemelog.jp/en/games/animal-well/items/) give the player repeatable physical experiments.

| # | What the player learns | Decision or future experiment |
|---|---|---|
| 1 | A thrown disc ricochets. A switch can be struck from the other side. | A knock can reach a recess without moving the hare. |
| 2 | The same disc fits through openings the player cannot. | Let projected light enter a space too small for a body. |
| 3 | Dogs chase the disc. A threat temporarily cares about something else. | A beetle needs a reason to follow the same lure twice. |
| 4 | You can stand on the returning disc and travel with it. | Keep the spring jump as a secondary use of the shell. |
| 5 | An updraft or spout can lift the ridden disc. | Future test — does an air current move the jumping hare too? |
| 6 | Taking the disc disturbs its guardian. A substitute restores the shrine. | Skip arbitrary replacement objects. Two live weights are enough. |
| 7 | The substitute is needed at another shrine. Moving it turns a known route into a pursuit. | Delay pursuit until players understand the animal without pressure. |
| 8 | A bubble supports a rider while slowly descending. | A light floating slowly is easier to study than an instant switch. |
| 9 | Creating the next bubble during a jump allows repeated ascent. | Avoid infinite ascent until room borders are vertically continuous. |
| 10 | Fans and geysers turn a sinking bubble into a lift. | Let the Windpipe explain lift if wind becomes a rule. |
| 11 | A fish head takes a bubble. Touching it there admits the player to the pipe network. | A shaft should look like a continuation of its destination. |
| 12 | A hummingbird hunts bubbles and limits familiar traversal. | Try a predator only after its prey has a reliable everyday use. |
| 13 | The Slink walks down stairs and triggers a switch after the player leaves. | The settled beetle is persistent pressure without a countdown. |
| 14 | The yo-yo reaches below a ledge and can get an animal's attention. | A tap below a ledge offers a visible experiment across heights. |

The second half draws on the [remote](https://animalwell.wiki.gg/wiki/Remote), [top](https://animalwell.wiki.gg/wiki/Top), [K medal](https://animalwell.wiki.gg/wiki/K._Medal), [secret directory](https://animalwell.wiki.gg/wiki/Secrets), [endings](https://animalwell.wiki.gg/wiki/True_ending), [rabbit puzzle](https://animalwell.wiki.gg/wiki/Bdtp) and [broken messages](https://animalwell.wiki.gg/wiki/Broken_Messages).

| # | What the player learns | Decision or future experiment |
|---|---|---|
| 15 | The remote operates receivers in the current room. Obstacles become switchable during a jump. | The window changes two nearby surfaces with one gesture. |
| 16 | Its pulse also outlines nearby chests through walls. | Use the same window as the preview of the hidden layer. |
| 17 | A household TV responds to the remote. The faces form a flute clue. | Give incidental scenery a response. The spiral rewards a second look. |
| 18 | UV marks suggest where the top can excavate apparently solid ground. | Leave a faint pulse at a background secret. |
| 19 | A firecracker scares a roaming kangaroo into dropping a shard. Three complete a medal. | Avoid requiring repeated encounters for a single deduction. |
| 20 | The flute translates directions into notes. Different forms of notation point to the same action. | Pair every sound with a visible ripple. |
| 21 | A learned flute phrase returns you to a warp hub from far away. | Shortcuts should be usable on a fresh save. |
| 22 | Returning the four flames opens the floor. The apparent hub has another role. | Reveal that the first eye has an interior. |
| 23 | A full egg collection yields a special egg. Hatching it changes what a feared creature can do for you. | Let the goal organism respond to its own organs. |
| 24 | Sixteen secret rabbits become ordered navigation data through their ear postures and a UV diagram. | Avoid a long collection step before players can test a theory. |
| 25 | Exceptional behaviors, including overwhelming a hummingbird, yield fragments that fit a previously seen poster. | An odd reaction should reframe a visible landmark. |

## Tunic

See the [designers on hidden paths and the manual](https://www.gamedeveloper.com/design/designing-content-for-no-one-an-interview-with-the-team-behind-tunic), the [manual](https://book.tunic.wiki/books/tunic_manual_untranslated.pdf), [item guide](https://tunic.fandom.com/wiki/Items) and [fairy and treasure walkthrough](https://gemelog.jp/en/games/tunic/secrets/).

| # | What the player learns | Decision or future experiment |
|---|---|---|
| 1 | Walking behind architecture can reveal a route that seemed to end. Traversing it backward teaches the trick. | Use a returning shaft to explain a location the player saw earlier. |
| 2 | Holding an existing input lets the fox pray. Several old landmarks suddenly respond. | Hold the same input to reveal what a short tap missed. |
| 3 | Praying on gold platforms enters a connected transit space. | Shafts are visible in both slices. |
| 4 | Dark monoliths can be powered by prayer. Their connections reveal a network. | Make two nerves visibly converge before the organ reacts. |
| 5 | Ringing two bells opens the Sealed Temple. Each tower makes a distant objective legible. | Let each branch solve a distinct problem. |
| 6 | Inventory offerings become permanent stat improvements at a shrine. | Avoid a stat economy in the first few rooms. |
| 7 | A grapple interacts differently with lightweight targets and solid anchors. | Response depends on the receiver. Moths hear, beetles see. |
| 8 | Using the ice dagger and wand together projects freezing at range. | Combine projected light and pressure. |
| 9 | Freezing an enemy first makes it an anchor you can grapple toward for the Regal Weasel. | Let a moving animal become a stationary tool. |
| 10 | The Hero's Laurels let the fox dash over short stretches of water and gaps between debris. | Try a depth jump across a gap in a future room. |
| 11 | A route opened at night can be approached in daylight to reach the Cathedral treasure. | Use knowledge from deep anatomy on the outer surface. |
| 12 | The Holy Cross refers to directional input already available. A patterned door is a readable instruction. | All essential inputs exist on arrival. |
| 13 | Short perpendicular marks on a traced line mean a repeated direction. | Avoid extra notation until the basic signals are clear. |
| 14 | A seeking sequence points toward an unsolved fairy. It narrows the search while preserving the deduction. | An optional reflection shows one action at a time. |
| 15 | A nighttime ghost's dance supplies the directions for a fairy. | Make the demonstration move like the live animal. |
| 16 | A light pattern in a room supplies a route. Watching it move matters. | The eyelid opening is a response the player can reverse. |
| 17 | A pillar's markings require tracing around its surfaces. | Hold the aperture over one feature and then walk behind it. |
| 18 | A fountain uses counts and connections to order inputs. | Only add counting if the organ itself explains the count. |
| 19 | A windmill's blades distribute one pattern across a moving object. | Test a rotating clutch in a later chamber. |
| 20 | A compass annotated with musical intervals translates wind chimes elsewhere into directions. | Give pitches a visible equivalent before using them as clues. |
| 21 | A chest in a manual screenshot is missing from the actual starting area. The mismatch is actionable. | The pulse in the spiral is an invitation to look again. |
| 22 | Soaking the booklet by standing in water reveals a clue on page one. | Use the map as a view into the second layer. |
| 23 | Four movable red skulls belong in a single hole. The set dressing shares a physical rule. | Real beetle weight works on the same membrane as hare weight. |
| 24 | The [Golden Path](https://tunic.wiki/books/secrets/page/the-golden-path) treats page numbers as addresses. Fragments of artwork assemble into one continuous input. | Postpone any global decoding task until local evidence is strong. |
| 25 | The [Glyph Tower](https://tunic.wiki/books/secrets/page/glyph-tower-puzzle) reuses the great solution from a transformed viewpoint. Trophies provide access to this deeper question. | A second reading should reveal a different behavior. |

## Fez

Sources include the [room walkthrough](https://steamcommunity.com/sharedfiles/filedetails/?id=144370815), [anti-cube locations](https://fez.fandom.com/wiki/Anti-Cubes), [Zuish language](https://fez.fandom.com/wiki/Zuish_Language), [observatory](https://fez.fandom.com/wiki/Observatory), [red cubes](https://polytron-fez.fandom.com/wiki/Red_Cubes) and [contemporary account of the monolith search](https://arstechnica.com/gaming/2012/04/why-it-took-almost-a-week-for-the-world-to-completely-finish-fez/).

| # | What the player learns | Decision or future experiment |
|---|---|---|
| 1 | Rotation changes which separated ledges touch in the current projection. | Projection changes which ground supports the same horizontal position. |
| 2 | A solid-looking tower hides doors on other faces. | A cut into the same landmark should reveal an interior. |
| 3 | Vines on adjacent faces let climbing continue around a corner. | Make horizontal routes meet at their actual edges. |
| 4 | Turning a crank moves a platform. View changes can be coupled to machinery. | Let a device expose both its input and consequence. |
| 5 | Eye blocks rush together when lined up. The alignment itself triggers movement. | Two halves of a bell reward illumination in the same place. |
| 6 | A carried bomb opens cracked walls and hidden routes. | Prefer the existing tap over a new consumable. |
| 7 | Lowering water at a control changes the ocean elsewhere, exposing doors. | Try a shared waterline only if both chambers show the change. |
| 8 | Small portals return the player to a hub after isolated climbs. | Use a short circuit of rooms before adding teleportation. |
| 9 | World map nodes indicate rooms with unresolved secrets. | Show the actual chamber silhouette even when dimmed. |
| 10 | Both cubes and anti-cubes count toward doors. Different skills contribute to the main route. | Allow either middle branch to reach the Sleeper. |
| 11 | A treasure map locates platforms readable from a particular orientation. | The second view of the map exposes elevated paths. |
| 12 | Four owl portraits point to real locations. The birds appear at night and converge at a statue. | A recognizable creature is a more memorable landmark than a number. |
| 13 | Markings on the four sides of a bell specify the number of strikes on each face. | Use bell anatomy as evidence before introducing sequences. |
| 14 | A tuning fork conveys left and right through vibration or sound. | Never require audio alone. |
| 15 | The clock faces have distinct periods. Each yields a reward at the top of its cycle. | Delay clocks until players can reason without timing pressure. |
| 16 | A device displays the shape associated with each input, letting the player make a dictionary. | Use the first flower as a reproducible light experiment. |
| 17 | A vertical stack of tetrominoes becomes an input sequence after reorientation. | Avoid a new alphabet for the slice. |
| 18 | A classroom links known quantities and number symbols. | First show an example with an obvious cause. |
| 19 | The fox and dog tableau suggests a familiar sentence that cracks the alphabet. | Let posture make animal intent legible. |
| 20 | Hat placement in a portrait encodes a series of turns. | A repeated orientation could point to a later shortcut. |
| 21 | A block puzzle asks for the cube arrangement absent from the examples. | Ask what is missing. In the last room it is darkness. |
| 22 | Telescope constellations can be read as the familiar shape language. | Leave constellation codes out of this build. |
| 23 | Red stellar flashes through the same telescope carry a separate binary puzzle. | Consider a second clue in the same motion after testing the first. |
| 24 | Lettered blocks can spell a hidden answer. Rotating a block changes the usable letter. | Give the back of a familiar object a practical role. |
| 25 | The burnt map leads to the black monolith. Players found its second input by exhaustive search. Its intended derivation remains uncertain. | Reject any mandatory step whose best solution is brute force. |

## Monomoon

This section draws on the [developer FAQ](https://steamcommunity.com/app/3285880/discussions/0/563673245657699884/), [game description](https://store.steampowered.com/app/3285880/MONOMOON/), [update notes](https://steamcommunity.com/app/3285880/) and linked player solutions. The specific routes below are community reports. Some puzzles allow other approaches.

| # | What the player learns | Decision or future experiment |
|---|---|---|
| 1 | Walking and placing the moon are independent. The player can attend to two locations at once. | The pointer can lead an animal as the hare walks elsewhere. |
| 2 | [Moonlight](https://steamcommunity.com/app/3285880/discussions/0/563674503965583029/) brings out information on objects. | Looking through the shell reveals veins and dormant light. |
| 3 | The moon can keep a [remote switch](https://steamcommunity.com/app/3285880/discussions/0/563673525951403559/) active while the body travels. | Projected light can travel while the body holds a plate. |
| 4 | A short delay after releasing a switch can leave time to warp. | Avoid requiring a frame-perfect change of depth. |
| 5 | A cube can supply height, then serve as a weight on a trigger. | The beetle offers weight and a higher jump. |
| 6 | A slide becomes a roll, preserving enough momentum to pass low obstacles. | Keep momentum in midair during a depth change. |
| 7 | Sliding while moving a cube can open the path and let the roll strike a wall behind it. | First test interactions separately at walking speed. |
| 8 | A frog can swallow the cursor. A creature obstructs one hand while the body remains free. | Animals should change the effect of an input predictably. |
| 9 | A [held platform](https://steamcommunity.com/app/3285880/discussions/0/563673245657960497/) can remain relevant offscreen. | Keep distant effects local to adjacent, visible anatomy for now. |
| 10 | Slow pipe motion gives time to switch between distant controls. | A delay should make a cause readable. |
| 11 | A [grabber and crabs](https://steamcommunity.com/app/3285880/discussions/0/563673245658051620/) turn enemy positioning into a delivery problem. | Ask the player to guide an animal indirectly. |
| 12 | A [laser](https://steamcommunity.com/app/3285880/discussions/0/563673245657878442/) must pass through multiple orbs. Route it with angled pieces. | Retire the beam-through-rings exercise. |
| 13 | The large central orb can itself belong to the set of laser targets. | Try making the large background landmark the target. |
| 14 | An [elevator](https://steamcommunity.com/app/3285880/discussions/0/563674159937226848/) uses the coordinate system of the map. | Let map positions be literal, derived from terrain. |
| 15 | The world's written language is optional. Its numeral system matters for late deductions. | Use body language before numerals. |
| 16 | [Steam trails](https://steamcommunity.com/app/3285880/discussions/0/563673525951504018/) in the bath resemble the strings of the lyre. The animals' apparent sizes can mislead. | Make the reflection use the same shapes as real pressure organs. |
| 17 | A [hidden castle flame](https://steamcommunity.com/app/3285880/discussions/0/563673525951401246/) changes what the moon can reveal. | A held tap changes the receiver of the light. |
| 18 | Crimson light works on the map and the book. The interface participates in the world. | Let the player inspect both depths on the map. |
| 19 | Individual paintings yield notes. Their order and the destination of the performance are separate clues. | Show one clue near the first use of its rule. |
| 20 | A [painting](https://steamcommunity.com/app/3285880/discussions/0/563673525951592373/) illustrates an action with the map. The scene itself can be imitated. | A small reflection should demonstrate a physical action. |
| 21 | A [map lock](https://steamcommunity.com/app/3285880/discussions/0/563673525951494204/) changes traversal and even affects a creature's available route. | Changing the map should never secretly change the controls. |
| 22 | A [fire-bearing moon](https://steamcommunity.com/app/3285880/discussions/0/563673525951434367/) and the body can end up in different rooms after death. | Reserve death-based experiments until recovery is effortless. |
| 23 | A nearby offscreen moon can be retrieved from an adjacent room. Adjacency matters more than the walked route. | The next room should be spatially next door. |
| 24 | The [skull relic](https://steamcommunity.com/app/3285880/discussions/0/563673525951592373/) asks for a death at a particular place. Its cause may come from elsewhere. | Avoid mandatory failure as a lesson in the first study. |
| 25 | [Successive endings](https://steamcommunity.com/app/3285880/discussions/0/563675149083157952/) connect moon fragments, the sky temple, a crown constellation and restoring the moon. A reward also explains where to look next. | Reward an extra observation separately from reaching the ending. |
