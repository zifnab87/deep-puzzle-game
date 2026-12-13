# Choosing one mechanic to build around

The twenty studies are alternatives. Each has a single starting rule, a sequence of wrong predictions and a final return that draws on the earlier experiments. The sequence can be viewed in any order. The notes below contain spoilers.

## Three I would test first

**For a game about movement, start with The Red Thread.** It uses a jump to control something beyond the jump. A high route delays a moving weight. A second reading of the same high route avoids an unwanted contact. The last room changes your reason for acting without changing what the controls do.

**For a game about knowledge, start with The Office of Names.** An apple wearing a key label works on a machine that checks labels. It still has the size and weight of an apple. Once players understand who or what can read a sign, they can make predictions about a new district without a new tutorial.

**For a game with a surprising second half, start with The House in Your Bag.** One set of environmental rules governs what happens in the world and what happens inside an ordinary-looking inventory. When the player can enter that space, arranging equipment has already been a form of architecture for hours.

These are design recommendations. The tests at the end of each study are proposed experiments for a future playable prototype.

## Index

| No. | Core mechanic | What to watch for | Return |
| --- | --- | --- | --- |
| 01 | [The Red Thread](#thread) | Sew a route for a moving brass weight. | The night shift |
| 02 | [A Pocket of Down](#down) | Trade gravity with marked objects. | The fourth fruit |
| 03 | [The Stolen Hole](#aperture) | Lift a hole and put it somewhere else. | The bottomless door |
| 04 | [The Held Note](#resonance) | Sing to stop things tuned to a note. | A silent third voice |
| 05 | [The Last Landing](#courier) | A moth carries a trace of its last landing. | The unread letter |
| 06 | [A Crease in the World](#fold) | Fold a distant surface onto your own. | The reverse of home |
| 07 | [The Black Stair](#silhouette) | Stand on shadows. Light erases them. | The stair that isn’t |
| 08 | [One Sea](#waterline) | Many pools share a single supply of water. | What the sea remembers |
| 09 | [The Quiet Boot](#impulse) | Steal an impact and spend it in one kick. | Strike from below |
| 10 | [The Walking Alphabet](#script) | Read one word in ink, motion and maps. | The word for silence |
| 11 | [The Unattended Body](#sleep) | Dream while your body keeps moving. | Your own visitor |
| 12 | [A Coat of Weather](#sail) | Catch air and teach a room to blow. | Down the updraft |
| 13 | [An Orchard of Hours](#seasons) | Pass a year between living things. | The parent of the tree |
| 14 | [The Office of Names](#names) | Exchange labels to change how things act. | Who owns the key? |
| 15 | [The Brass Viewfinder](#frame) | Turn apparent size into real size. | An eye in the cup |
| 16 | [The House in Your Bag](#satchel) | Your bag is a room you can enter. | Inside the lining |
| 17 | [The Polite Reflection](#twin) | A twin copies only what it can see. | Bow to nobody |
| 18 | [The Room Between Notes](#interval) | Move to change when echoes return. | Listen to the nest |
| 19 | [A Smaller Inside](#dollhouse) | Send things through a working model. | The house nobody built |
| 20 | [The Sky Is a Map](#atlas) | Connect two stars to make solid ground. | The first blank page |

<a id="thread"></a>

## 01 · The Red Thread

Hold Stitch as you move. Release it and a brass shuttle runs your route from the start at constant speed. Only the shuttle has weight. Join the ends to repeat.

Make path length tangible. A stair that jumps in place and a flat sprint can have the same endpoints but different durations. For a world map, keep a closed stitch running in the last room and let the next room hear it through a shared pipe.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. The late train | On the first crossing the shuttle arrived later if you jumped. A longer arc gives you time to stand in the return passage. |
| 2. Two dark beats | The eye only blinked where the path physically crossed its beam. You can avoid the plate by raising the return path just a little. |
| 3. The hungry clasp | Taking the pebble meant losing the seed. Start before the unwanted object to give yourself room to avoid its touch. |
| 4. A crossing in ink | One trip rang two bells in sequence. Count the touches that the shuttle makes, including the trip back. |
| 5. The perpetual loom | When the last stitch touched the first one, the same shuttle kept coming back. Neither your presence nor a second launch was needed. |

### The return · The night shift

Ring the tailor’s hidden alarm twice while keeping the main gate shut. The little bell above the first plate is wired to a second passage. The mark under the bell is a loop, and the floor switch cancels its count.

**Failed input**  
*Run back over the plate*. The first chime registers, then the weight hits the plate. The small counter empties. Opening the obvious door is what erases your progress.

1. **Hold Stitch at white pin**  
   Mark the first pin, treating the plate like the pebble you had to avoid. Put the start well to its left. *From The hungry clasp*.
2. **High jump Right through bell**  
   Touch the high bell at your apex. Land beyond the plate without stitching the floor across it. *From A crossing in ink*.
3. **Low jump Left over plate**  
   Clear the plate by a boot, passing below the bell. You want exactly one ring on each circuit. *From Two dark beats*.
4. **Land on start, release Stitch**  
   Fuse the two ends. A single thread now plays the note at fixed intervals all by itself. *From The perpetual loom*.
5. **Walk under it, Down at second ring**  
   Stand in the hollow under the route. Two uninterrupted rings send the entire floor down into the station. *From The late train*.

**Prototype test**  
Put two equal seams beside a corridor and let the player watch both shuttles. Can they make one arrive late without waiting on the spot?

[Room data](fieldbook/thread.json) · [Animation](art/plays/thread.gd)

<a id="down"></a>

## 02 · A Pocket of Down

Point and tap Trade. You and the marked body swap directions of gravity, even through glass. Velocity survives. A traded direction stays with that body until you exchange it again.

Treat direction as a conserved resource. A height obstacle becomes an accounting problem once a player realises a pear can keep a direction while they carry another one elsewhere.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. Inverted orchard | The fruit took your old direction and kept it after the exchange. There is no reason it has to fall vertically. |
| 2. A heavy favour | The scale cared about weight. It kept the other half of the mechanism working while you crossed the room. |
| 3. Sideways rain | That cart introduced a direction the trees never supply. You can leave the aqueduct while you are still falling right. |
| 4. The empty corner | The wall would have stopped you if your sideways speed vanished on the second trade. The same small delay keeps you aloft here. |
| 5. The missing north | A direction can spend time inside an object before you recover it. The white arrow shows who owns each direction now. |

### The return · The fourth fruit

Make a sideways harvest in a room that contains no right-pointing arrow. A pear near the top-left gutter has no stem. It waits in a shaft that opens to the previous room. Gravity remains with its owner across a threshold.

**Failed input**  
*Leave right in the other room*. Nothing in the orchard supplies a horizontal direction. The detached pear merely falls back to the ceiling when you trade down.

1. **Trade with cart in aqueduct**  
   Borrow right before travelling back. A white arrow inside the doorway shows what you are bringing with you. *From Sideways rain*.
2. **Hold Right across threshold**  
   Carry that direction through the shaft. Do not recover down from the waiting block yet. *From The missing north*.
3. **Trade with the loose pear**  
   The fruit gets right, you get up. It shoots along the underside of the roof into the dark chute. *From Inverted orchard*.
4. **Trade block before roof**  
   Use your upward momentum to reach the upper nook, but take down from the waiting block before contact. *From The empty corner*.
5. **Land on scale as pear hits stop**  
   The pear keeps the side switch pressed. Your body supplies the other weight. The orchard turns on its hinge. *From A heavy favour*.

**Prototype test**  
Remove all arrow labels for half a second after each trade. Can the player point to the owner of the horizontal pull before they reappear?

[Room data](fieldbook/down.json) · [Animation](art/plays/down.gd)

<a id="aperture"></a>

## 03 · The Stolen Hole

Peel a gold-rimmed opening. Its old surface becomes whole. Press it onto any face to cut an opening of the same size, turned to that surface. You can carry just one absence.

Track what has *stopped* being a passage. The strongest late possibility is closing a leak on one side of the map and opening a sight line on another with the same move. Leave both places accessible on a bad placement.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. A door in the floor | The opening changed faces at the first wall. Turn it back onto the floor to create a route for both the traveller and the loose key. |
| 2. Stop the leak | The boat only rose while the old drain was gone. Whole surfaces are as useful as holes. |
| 3. The borrowed sun | Taking the light’s own entrance made the second opening useless. Keep a complete route from the source to the target. |
| 4. The returning key | The key was safe to move only after its whole outline had cleared the ledge. Watch for that little bounce. |
| 5. No return address | You stole the doorway from its reverse face. A concealed rim under the starting floor is just as real as the one on top. |

### The return · The bottomless door

Get under the very first grate without falling through it forever. A glint below the grate is a second rim viewed edge-on. The first pit and the underside of the locked wall occupy the same shaft.

**Failed input**  
*Peel the hole on the way down*. The grate heals above you, sealing your return. The falling key lands on the wrong side of the solid ceiling.

1. **Down + Peel the first grate**  
   Close the obvious drop. Keep its opening ready while the key rests on the narrow shelf. *From Stop the leak*.
2. **Up + Press beneath key**  
   Send the key down onto the newly solid floor. Let it bounce before you move the hole again. *From The returning key*.
3. **Peel shelf, Press into light**  
   Route the bright beam through the partition. It reveals a spare opening on the wall behind the shaft. *From The borrowed sun*.
4. **Peel spare rim while standing**  
   Take that second opening from the far face while the grate is still solid. Leave the light passage in place. *From No return address*.
5. **Press floor, drop with key**  
   Open the grate under both of you. The lit passage guides the key into the visible latch below the original room. *From A door in the floor*.

**Prototype test**  
Give a player the grate and a spilling tank. Do they try taking the drain on their own after using a hole only as a door?

[Room data](fieldbook/aperture.json) · [Animation](art/plays/aperture.gd)

<a id="resonance"></a>

## 04 · The Held Note

Touch a sounding body, then hold Hum to prolong its note. Anything with a matching ripple stops where it is. Release and it continues with its old speed. You can sing one pitch at a time.

Keep the number of simultaneous pitches small. A foundation of two tones and clear visual ripple sizes can support timed bridges, selective sieves and an echo choir. A room with no sound should be solvable by watching the same cues.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. Rainhold | The rain held still only as long as a note sounded. A hum buys time to change your position before the next note. |
| 2. The wheel’s tooth | The wheel became a level bridge only when you stopped it at the notches. These two lower ledges need the same alignment. |
| 3. A sieve of sound | Two rings picked out ice while the falling water continued. Each material can keep its own voice. |
| 4. A stolen impact | The stone kept its speed after a rest. Let the droplet fall early enough for its echo to catch it on the lower line. |
| 5. The choir of one | The returning note did the work of a second singer. A shell keeps singing for as long as the note you put into it. |

### The return · A silent third voice

Cross the rain twice and deliver a frozen echo to the chapel alcove. The chapel shell is carved inside the waterfall. Its echo will be carried by a droplet as long as that particular drop stays suspended.

**Failed input**  
*Release the held note immediately*. The echo falls with the first drop, sounding below the alcove. There is no answering voice to hold the return path.

1. **Jump at the bell, hold low Hum**  
   Suspend the same first staircase. Stop on its middle drop, beside the shallow shell. *From Rainhold*.
2. **Turn into shell, sustain low**  
   Store a full note in the alcove. A bright ring appears inside the middle drop before the echo starts. *From The choir of one*.
3. **Release at the silver line**  
   Let the singing drop fall exactly one notch. Its stored echo takes over at the height of the hidden lower stair. *From A stolen impact*.
4. **Tap high fork + hold Hum**  
   Use the echo’s low voice to keep the water still. Sing the high pitch yourself to stop the falling crystal. *From A sieve of sound*.
5. **Jump Left twice under ledge**  
   Travel below the original start on the two different notes. Land inside the underside of the bell tower. *From The wheel’s tooth*.

**Prototype test**  
Play the ice puzzle muted. Can players distinguish wrong pitch from bad timing before trying again?

[Room data](fieldbook/resonance.json) · [Animation](art/plays/resonance.gd)

<a id="courier"></a>

## 05 · The Last Landing

Offer a dark, still hand to earn a moth’s trust. Hold Call to lead it. Release to let it land. Its feet carry a single trace from that landing until another surface, water or a strong light changes it.

The valuable state is a moth’s most recent landing. One scent, one hot coal or a spot of ink makes perching a consequential action. A garden can become a memory of the route you took through it.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. Night watch | The third pulse meant the moth accepted a still hand. This is how you get the original resident instead of a passing visitor. |
| 2. Beacon blink | Two flashes made it come to the light, then stop in the dark. That short pause gives you time to choose a loading point. |
| 3. Pollen ferry | One landing spent the whole load of pollen. Treat the second delivery as a fresh trip. |
| 4. Lantern keeper | The ember stayed lit only above the spray. Take the high path for anything you need to keep dry. |
| 5. The other hand | Glass blocked your hand but the moth still landed opposite it. Use the same trick as a precise stamp. |

### The return · The unread letter

Deliver the outline of a wing to the sealed letter in the roost. The envelope above the old nest has a wax face. It lies beyond the glass. The small red coal near the landing can soften wax from either side.

**Failed input**  
*Call the moth directly to wax*. The wax softens, but the first landing uses up the ember. The cold moth cannot carry the ink the same way twice.

1. **Crouch at the dark ring**  
   Let the three antenna lights finish. The roost must give you its original moth for the wing shape to match. *From Night watch*.
2. **Shade twice, then Call at coal**  
   Bring it to the safe ember. A warm mark forms on its feet. *From Beacon blink*.
3. **Call Up to wax, release**  
   Use the first delivery to warm the letter from the far side. The wax stays soft for one trip back. *From Lantern keeper*.
4. **Call to ink, return above spray**  
   Reload at the black flower. Preserve this second cargo by taking the high way back. *From Pollen ferry*.
5. **Palm to glass, release Call**  
   Let the courier press the inked wing into soft wax. It leaves an address drawn in the pattern of its veins. *From The other hand*.

**Prototype test**  
Offer a resting spot halfway across. A player should notice the missing dust and decide to pass over it next time.

[Room data](fieldbook/courier.json) · [Animation](art/plays/courier.gd)

<a id="fold"></a>

## 06 · A Crease in the World

Stand on a stitch and hold Fold. Everything beyond that vertical line swings toward you like a page. Touch a folded surface to change sides. Unfold to ride it back. Wet ink and moving objects transfer at contact.

Use offset as a ruler. A vertical fold through coordinate c sends x to 2c − x. A one-tile change in the seam moves the print two tiles. Leave some targets deliberately unreachable until an object itself can be moved.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. The turned page | The worm had to get onto the folded page before it could travel. The ink ledge is another surface you can ride. |
| 2. Wet autograph | One stitch of error doubled the printing error. The second stitch is the exact midpoint between source and destination. |
| 3. Rain on the back | A full cup took three drops in contact. The silver edge tells you when all of the receiving surface is wet. |
| 4. Against the grain | Moving left on the folded page moved the returning wheel right. Walk into the fold to move its print outward. |
| 5. A signature inside | Your weight was what printed the boot onto the reverse face. The wet page needs the same pressure here. |

### The return · The reverse of home

Print a working ledge on the back of the first page and stand on it. The faint rectangle below the starting bank is an unprinted platform. A wet bootprint on a returning page appears on its opposite face.

**Failed input**  
*Print from the fixed bank*. Only a dark smudge remains on the near face. The other page receives no weight and the underside stays blank.

1. **Stand on the second seam**  
   Choose the line halfway between the wet block and the blank rectangle below the starting bank. *From Wet autograph*.
2. **Hold Fold for three drops**  
   Wait until the underside of the far platform is completely inked. The third drop makes the edge shine. *From Rain on the back*.
3. **Jump Left onto turning lip**  
   Press both boots onto the moving page while it is still folded over the first. Your weight transfers the whole outline. *From A signature inside*.
4. **Walk outward, release Fold**  
   Walk left into the crease as it opens. The mirrored movement pushes the inked ledge out underneath you. *From Against the grain*.
5. **Drop Left to the reverse**  
   Let the original ledge pass overhead. Land on the new print in the gap under the place you started. *From The turned page*.

**Prototype test**  
Let a player choose between two seam positions. Can they explain why the incorrect print is twice as far off as the seam?

[Room data](fieldbook/fold.json) · [Animation](art/plays/fold.gd)

<a id="silhouette"></a>

## 07 · The Black Stair

Hood your lantern to stand on a shadow. Open the hood to destroy it. Pin fabric between a lamp and a wall to cast your own stairs. Where two independent shadows overlap, the wall shows through again.

Silhouettes solve three problems at different times. They support, obscure and cancel. A tall shadow that was a staircase on the first visit could hide a moving animal on the return.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. Shadow tread | A dark edge really carried your boots when the hood was shut. The lowest stair gives you a place to work from. |
| 2. Shadow tailor | A small cape cast a huge shadow near the lamp. The lower lamp can cover all three stairs with one piece of fabric. |
| 3. A hole in black | Light took the dark floor out from under the stone. The real stone under this stair stays solid in the light. |
| 4. Two negatives | Where two shadows overlapped, the wall was bright enough to fall through. Look for that line at the middle step. |
| 5. Your missing shadow | Your own outline counted as the second shadow. It can remove a ceiling at the instant your head would hit it. |

### The return · The stair that isn’t

Reach the top step from below with both feet in the light. Every dark step in the first court has two faint edges. A second lantern below the water casts the same staircase upside down.

**Failed input**  
*Uncover lantern on the way up*. The double shadows lose their lower partner. The supporting dark edges vanish with them. Relight only from the last real stone.

1. **Hood lamp + step on first shade**  
   Stop halfway up the first staircase. Inspect its silver underside instead of climbing straight to the top. *From Shadow tread*.
2. **Pin cape next to lower lamp**  
   Project three broad reflected shadows upward. Adjust their scale by sliding the cloth toward the water. *From Shadow tailor*.
3. **Down through overlapping middle**  
   Drop through the bright strip where the two middle shadows cancel. Catch the neighbouring reflected edge. *From Two negatives*.
4. **Jump Right with Shade held**  
   Your silhouette cuts a temporary opening in the upper step as you pass through from below. Keep the lamp hooded. *From Your missing shadow*.
5. **Release Shade on inset stone**  
   The vanished step reveals a stone footrest hidden inside it. Your lantern lights both sides of the arch. *From A hole in black*.

**Prototype test**  
Draw separate edges for overlap and illumination. Can a player say which event will make the floor disappear and which one will make it reappear?

[Room data](fieldbook/silhouette.json) · [Animation](art/plays/silhouette.gd)

<a id="waterline"></a>

## 08 · One Sea

Water cannot be created. Sinking volume raises the common surface. Prime a hose to drain from a higher pool into a lower one. Even after leaving a room, the same surface still carries objects and redirects light.

Use the waterline as a remote display. Across several rooms, the same small rise can float a ferry, shift a reflection and erase a tunnel. Work out where the player can always climb out before building more connected pools.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. Overflow | The old overflow only worked with the entire stone submerged. A body of equal volume can take its place. |
| 2. Prime the siphon | A primed pipe kept flowing below the intake. Lifting its end above the water broke the chain. |
| 3. The distant keel | A weight on one side raised the boat on the other. The same invisible pipe ties this room to the cistern. |
| 4. Stillwater lens | The angle of the reflection gave away the surface height. A single bright mark is enough to read a distant pool. |
| 5. The diver’s share | When you climbed out, the suit kept the water level steady. Try that exchange in the opposite direction. |

### The return · What the sea remembers

Withdraw the original stone without lowering the beam in the distant cistern. The small mark on the overflow tank is a miniature sight glass. A bright line in it still moves with the water in the other rooms.

**Failed input**  
*Lift the stone first*. The remote surface falls and the siphon draws air. Filling the local pool afterward cannot restart it from here.

1. **Return with keel submerged**  
   Leave the ferry block on the bottom before you come back. Its displacement buys one notch above the intake. *From The distant keel*.
2. **Stand at the sight glass**  
   Look through the little slot above the original overflow. The distant mirror beam is visible here as a single short line. *From Stillwater lens*.
3. **Step in as you lift the stone**  
   Replace its submerged volume with your body. Hold still when the remote glint returns to the scratch. *From The diver’s share*.
4. **Lower full hose one notch**  
   Transfer the extra water stored upstream until it replaces your own volume. Never expose the upper inlet. *From Prime the siphon*.
5. **Step out, roll stone Left**  
   Place the freed stone on the old loading shelf. The water still flows and the second weight opens the lower store. *From Overflow*.

**Prototype test**  
Hide the boat and show only a reflecting slit in the first pool. Can the player predict whether the far side is high enough?

[Room data](fieldbook/waterline.json) · [Animation](art/plays/waterline.gd)

<a id="impulse"></a>

## 09 · The Quiet Boot

Tuck both heels to focus a landing. Hold Catch at impact to store the impulse and stop the moving body. The next Kick releases it along your facing. One charge fits. Greater mass turns it into less speed.

There is only one storage slot. A charged boot is a liability when the next hazard must be stopped on contact. One kick can send either the object or the player moving, depending on which side is fixed.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. Heel chime | The striker rang when the compressed skin kicked back. A hit from below can start the very same motion. |
| 2. The silent landing | The empty boot kept a landing quiet by taking the impact. A silent landing here also charges your first kick. |
| 3. The wrong mass | A single charge moved the light cart farther. The little brass toe can reach the skin when the casing cannot. |
| 4. Stop the mill | The turning rim filled a boot even while you stood still. Keep it empty until the marked spoke reaches you. |
| 5. A fall with no end | The fixed anchor had nowhere to go. Kicking it sent you flying in the opposite direction. |

### The return · Strike from below

Make the first drum sound from underneath without landing on it. Below the drumskin a smaller brass heel points upward. Its mass matches the empty cart. A sideways kick into the fixed rim can reach the lower tunnel.

**Failed input**  
*Kick the bell directly*. The hammer is out of reach from below. You spend the charge on its heavy casing and slip past the tiny striker.

1. **Catch a high landing**  
   Keep the familiar drum silent. Store the whole fall in one boot and step onto the narrow rim. *From The silent landing*.
2. **Kick Left into fixed post**  
   Recoil down through the side opening, curving into the narrow underside of the drum. *From A fall with no end*.
3. **Catch at moving spoke**  
   Empty boots can take the turning impact. Hold the marked spoke until the small wheel goes still. *From Stop the mill*.
4. **Point Up at light striker**  
   Pick the thin brass toe under the skin. Avoid the massive drum case that surrounds it. *From The wrong mass*.
5. **Kick Up, release Down**  
   Send the light striker up into the skin. The reverse note wakes a hollow chamber below the mill. *From Heel chime*.

**Prototype test**  
Place a harmless falling object before a wheel. Does the player deliberately avoid storing the smaller impact on a second visit?

[Room data](fieldbook/impulse.json) · [Animation](art/plays/impulse.gd)

<a id="script"></a>

## 10 · The Walking Alphabet

A three-stroke word describes directions from a shared centre. Read the marks in time order. Reflections exchange left and right. Every matching object in the world accepts the same word through its own form of motion.

Preserve the relative centre in each medium. A footprint, a sequence of buds and a route can all be the same word. A late discovery can add a rest without changing the meanings of the earlier symbols.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. Afterwriting | The strokes disappeared one at a time. Their order was set by fading, even when you stood on the other side of the wall. |
| 2. Walking score | A landing meant a direction from the middle tile. Going through centre lets you start every mark from the same origin. |
| 3. Roller print | Turning the sheet swapped the two horizontal arrows. The notch showed which way to read time. |
| 4. The growing word | The three sprouts held one another when released together. This inscription can also hold several marks at once. |
| 5. A word of rooms | A whole room was one step of a larger word. The empty room might have a meaning even with no arrow in it. |

### The return · The word for silence

Erase the original wall inscription by spelling it from its other side. The lower corner bears a reversed wheel notch. The word you learned was Right, Left, Up. Behind the wall its first two arrows trade places.

**Failed input**  
*Reverse the time order*. Up, Left, Right reverses the order of the strokes. Looking through the sheet changes direction while keeping the three beats in place.

1. **Shade and watch all three**  
   Recover the word from the fading wall. Record which stroke vanished first without tracing anything yet. *From Afterwriting*.
2. **Grip lower edge, turn sheet**  
   The notch is on the other side. Read the arrows through the back as you did with the roller print. *From Roller print*.
3. **Left, centre, Right, centre, Up**  
   Use the reflected word while preserving its rhythm. The central slate sinks like a musical tile. *From Walking score*.
4. **Hold all three, release together**  
   Wait for all three root tips to meet. Their tension lifts the wall like the back cover of a book. *From The growing word*.
5. **Step through, Down + Chart**  
   Stand in the newly empty room and read its outline. The blank tile is a rest that can be inserted between any two words. *From A word of rooms*.

**Prototype test**  
Show the three arrows on the first wall, then hide the sheet at the pads. Do players return to the middle between notes?

[Room data](fieldbook/script.json) · [Animation](art/plays/script.gd)

<a id="sleep"></a>

## 11 · The Unattended Body

Hold Sleep on dry ground. Your dream can cross walls and touch blue objects. Your body keeps its weight, warmth and scent. Loud sounds wake you wherever the body has travelled. A dream cannot carry solid things back.

Keep the two locations legible. The body remains a physical participant while the dream can act through barriers. The deepest discoveries come when nobody is steering the body and its ordinary behaviour is exactly what a device needs.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. Sleeping partner | The body on the plate and the dream by the bell were both you. Waking reunited them at the body. |
| 2. Night crossing | A dream could pull the rope while your weight stayed on the moving floor. Steering the cart uses the same division of labour. |
| 3. A stolen blanket | The mouse dragged a warm moss blanket through the one-way flap. It can take the cart along if the tow ring is tucked inside. |
| 4. The soundproof bell | The bell did nothing when the felt stood between it and your ears. Keep the sleeper shielded while the cart is moving. |
| 5. Wake the other side | Breathing was an action your body could perform without your help. A dream can operate a second control in the same interval. |

### The return · Your own visitor

Bring the dream across the starting wall while your sleeping body arrives first. The plate at the entrance is also a cart. A little tuft of nest moss is trapped under its wheel. The first bell can reach both banks.

**Failed input**  
*Ring while cart is moving*. The bell wakes you during transit. Your feet touch the ground and the cart slides back. The hidden return latch needs a dream on both sides.

1. **Pull moss over plate + Sleep**  
   Curl into the blanket at the original switch. The nesting mouse takes hold of the little tow ring. *From A stolen blanket*.
2. **Dream Right + release brake**  
   Pull the blue brake through the wall. The mouse tows the cart with your sleeping weight still depressing its plate. *From Night crossing*.
3. **Grip curtain in front of bell**  
   Keep the first chime from reaching your ears. Wait until your body is completely behind the partition. *From The soundproof bell*.
4. **Dream Left, hold near latch**  
   Go back through the wall and lift the blue latch beside your empty starting spot. Your sleeping breath holds the far one. *From Wake the other side*.
5. **Let go of curtain, ring**  
   Wake where the cart stopped. Look back through the wall at the imprint of your dream on the old plate. *From Sleeping partner*.

**Prototype test**  
Let a sleeping body drift out of view. Can the player tell where waking will put them from the remaining rope and sound cues?

[Room data](fieldbook/sleep.json) · [Animation](art/plays/sleep.gd)

<a id="sail"></a>

## 12 · A Coat of Weather

A falling open cape catches moving air. Pin a corner to make it a vane and redirect that flow along your facing. The fabric holds no charge. When you need it permanently, build a source from the surroundings.

A pinned vane rearranges the room and temporarily removes the player's jump aid. The return is possible once the player can construct a self-sustaining source. A distant streamer should still indicate the direction after several rooms.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. Sailcloth | Opening the sail on the descent let the updraft carry you. Closing it midway lets you step off early. |
| 2. Gust stitch | The vane remembered which way you faced when you pinned it. A downward facing is normally a mistake. |
| 3. Mill reversal | Moving water to the other side of the axle reversed the exhaust. Watch the ribbon swap sides. |
| 4. Reed stop | Air from a covered reed had to escape through its other end. Look below the grille for the second jet. |
| 5. The breathing tower | Once the pipe powered the wheel, you could take the only cape away. Wait for the ribbon to keep moving on its own. |

### The return · Down the updraft

Run the original vent backward and sail into the sky below it. A ribbon hanging under the grille flutters inward every time the mill turns backward. A thin striped reed sits behind the vent.

**Failed input**  
*Pin the vane facing Up*. The starter gust reinforces the familiar current. The lower reed sucks air in. Jumping only sends you back to the weathervane.

1. **Jump Right, Sail on descent**  
   Ride halfway up the first vent and close the sail while the ledge is still within reach. *From Sailcloth*.
2. **Grip chute across axle**  
   Redirect the little cooling stream to reverse the fan under the vent. The high vane starts falling. *From Mill reversal*.
3. **Pin facing Down**  
   Catch the falling current and steer it under the grille. Leave the cape pinned until the buried reed sounds. *From Gust stitch*.
4. **Seal reed, take cape back**  
   Let the air loop drive its own fan. The loose ribbon now streams through the floor of the first room. *From The breathing tower*.
5. **Drop, then open Sail below**  
   Fall through the open grille. Catch the return jet from the other pipe and drift to the underside of the wall. *From Reed stop*.

**Prototype test**  
Can players predict which way the exhaust will turn before committing their only cape?

[Room data](fieldbook/sail.json) · [Animation](art/plays/sail.gd)

<a id="seasons"></a>

## 13 · An Orchard of Hours

Hold Pluck to rewind a living thing by one season. Your ring holds one season. Press Give against a second thing to age it. Each stage has its own structure. Anything that broke off before a rewind stays separate.

The ring conserves age. Permanence comes from detached objects. Stems, fruit and shells need a legible separation event. Decide how many useful detached objects can exist before a growing orchard clogs the puzzle.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. An early harvest | A single year took a tree to fruiting age. Start by spending the ring, even though the last step needs it empty. |
| 2. A younger lock | A root pulled out of the doorway when you made it younger. An empty ring can take the year that is blocking your way. |
| 3. Windfall | The fallen apple remained full-sized when you rewound its parent. You can get your year back without losing the new seed. |
| 4. The empty house | An empty husk and its inhabitant aged separately after hatching. The fallen fruit now has an independent history. |
| 5. One year twice | The pollen stayed on the mirrors while its plant grew young again. A detached bud can survive a similar exchange. |

### The return · The parent of the tree

Grow the orchard’s first tree from its own fruit and take the original year away. The old tree has a hollow trunk with a dry ring at its base. The big tree is keeping its own young shoot in the dark.

**Failed input**  
*Give the year back to the tree*. The parent grows up around the seed. It takes all the light. The detached seed cannot hatch while the tall crown exists.

1. **Give to the original tree**  
   Spend your one season to ripen its last apple. Leave the low shoot untouched. *From An early harvest*.
2. **Shake, wait, Pluck parent**  
   Let the fruit fall completely free. Take back the season. The shrinking trunk exposes a pocket of light. *From Windfall*.
3. **Give year to the fallen seed**  
   Change the age of the detached fruit. A new shoot opens inside the younger hollow parent. *From The empty house*.
4. **Shake shoot, reclaim the year**  
   Separate a bud before taking back the year again. The living bud stays in the opening of the parent. *From One year twice*.
5. **Pluck lock after feeding bud**  
   Give the spare year to the bud. With an empty ring, shrink the last root blocking the hollow. Walk inside the family tree. *From A younger lock*.

**Prototype test**  
Test a shaken and an unshaken branch. Can a player tell exactly which apple a rewind will take back?

[Room data](fieldbook/seasons.json) · [Animation](art/plays/seasons.gd)

<a id="names"></a>

## 14 · The Office of Names

Tap Name on two plaques to exchange them. Shape and mass stay put. Doors, animals and signs recognise a thing by the name above it. A plaque on your own hood belongs to the same system.

Each observer has a clear job. A reader checks a label. A scale checks mass. A door checks location. This distinction can support whole districts with different ideas of what counts as a resident, passenger or parcel.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. A brass apple | The store read the apple as a key. The reverse side of that exchange is a real key that now smells like fruit to the animals. |
| 2. A meal of stone | The forager followed a food plaque even if it was attached to a stone. Its gaze can point to an object you cannot reach. |
| 3. Declared cargo | The belt accepted you once the shipping label was on your hood. Stand still to make the handoff stick. |
| 4. A visitor from home | The courier read both the cargo name and the destination. Check both ends of a delivery before you dispatch. |
| 5. A road called home | A blank room could receive the name Home. Another real room, however small, is also a possible address. |

### The return · Who owns the key?

Reach the inside of the starting display without moving the real key or breaking the case. The little customs case is numbered as a room on the lift map. A miniature station plaque is riveted to its glass.

**Failed input**  
*Name yourself the key*. The glass accepts your label, but the return lift only moves parcels between addresses. You have no shipping name left.

1. **Name apple, then key**  
   Open the store using the apple. The real key stays behind the glass and wears the spare fruit label. *From A brass apple*.
2. **Call the fruit forager**  
   Let its nose point through the case. The forager reveals a second plaque hidden behind the key. *From A meal of stone*.
3. **Map + trade Home to case**  
   Put the home address on the little room. The display is now an addressable station on the chart. *From A road called home*.
4. **Swap your hood with crate**  
   Give yourself the cargo name. Stand very still next to the newly opened store counter. *From Declared cargo*.
5. **Pull return dispatch**  
   Travel as a parcel to the renamed Home. The clerk delivers you inside the same case you could never touch. *From A visitor from home*.

**Prototype test**  
Let an apple labelled Key open a reader and then fail on a key-shaped slot. Does the player predict both outcomes on the next pair of tests?

[Room data](fieldbook/names.json) · [Animation](art/plays/names.gd)

<a id="frame"></a>

## 15 · The Brass Viewfinder

Hold Frame over a loose object. It keeps the size it appears to have in the viewfinder. Shift focus between the near rail and the distant rail. Release to make that apparent size real at the new depth. Weight follows volume.

Commit to three marked focal planes. Perspective can otherwise become a search for a pixel-perfect camera position. A useful late twist is taking the known-size reference out of the picture, making the player supply a reference from their own equipment.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. A pebble of a hill | A far boulder became cup-sized when you kept its apparent size on a closer rail. The goal this time is a small shade. |
| 2. A heavy feather | A close feather became huge when moved to the distant rail. The same change can restore you after the tiny passage. |
| 3. Through the keyhole | The small key stayed the same size until you found a new sight line. Change where you stand before focusing again. |
| 4. Eclipse for sale | The coin shaded a single eye only at the middle click. One more click hides the entire reflection. |
| 5. A portrait passage | Your hood had a frame latch when you looked into the rear mirror. A curved reflection is another way to select yourself. |

### The return · An eye in the cup

Enter the little cup from the first survey and see what its curved lining reflects. The empty cup contains a polished dimple. The rear wall has a round dark mark at exactly the scale of that reflection.

**Failed input**  
*Release the boulder into the cup*. It solves the familiar weight puzzle, but the stone covers the mirror you need to frame yourself. Rest it on the rim instead.

1. **Frame boulder, focus near**  
   Shrink the distant boulder until it fits the small finder. Keep its silhouette locked to the brass grid. *From A pebble of a hill*.
2. **Slide to the middle stop**  
   Line it up over the outside edge of the cup. Its shadow cuts the central glare off the curved mirror. *From Eclipse for sale*.
3. **Release on rim, move inside sight**  
   Keep the centre clear. The distant reflection now shows a keyhole in the lining and a very small version of you. *From Through the keyhole*.
4. **Frame reflection, focus near**  
   Shrink yourself instead of the contents. Walk through the revealed glint while the boulder still blocks the glare. *From A portrait passage*.
5. **Frame from inside, focus far**  
   Project your little silhouette onto the back wall. Step out behind the landscape at normal height. *From A heavy feather*.

**Prototype test**  
Ask for a middle-sized shadow after teaching only near and far. Does the player use the eye marks to judge the size?

[Room data](fieldbook/frame.json) · [Animation](art/plays/frame.gd)

<a id="satchel"></a>

## 16 · The House in Your Bag

Open the satchel to expose its three pockets. Hold Pack beside a loose object to load it into the selected pocket. Left and Right move the divider. Heat, gravity, light and living things cross an open divider even with the bag closed.

The bag is a portable room. Heat, light and creatures keep running inside it. The small number of pockets makes it possible to reason about simultaneous effects. Every corner of the interface needs a clear physical meaning before a player can move inside it.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. A leaking pocket | The metal lining saved the crystal. The same partition can shield a living plant while the bag is open. |
| 2. A private spring | The coal and ice made water inside a closed bag. That lets you start growing something before the flap opens. |
| 3. A moth in transit | The lamp drew the moth through the flower in the middle pocket. The pollen travels while the flap is closed. |
| 4. A bag of stairs | Turning the satchel changed which pocket counted as the floor. A plant can climb that same vertical distance. |
| 5. Lost and found | You fit through the flap when the middle crate was gone. Inside the satchel you can reach things hidden behind its face. |

### The return · Inside the lining

Use all three pockets to open the stitched door at the back of the first hot hall. A tiny latch faces inward behind the hot coal. A snowflake, leaf and moth are stitched on the outside in reverse order.

**Failed input**  
*Enter before closing hot divider*. The new air feeds the coal. The plant shrivels and the moth leaves through the open flap. Your steps no longer reach the latch.

1. **Pack ice beside coal, thaw**  
   Turn the old failed delivery into a little spring. Move the water into the centre while the dividing wall is open. *From A private spring*.
2. **Pack seed and moth, lamp Right**  
   Pollinate the middle pocket. A stem starts growing inside the bag when the moth passes through. *From A moth in transit*.
3. **Drop and tilt upright**  
   Raise the wet centre pocket into a shaft. The stem now climbs toward the latch sewn in the lining. *From A bag of stairs*.
4. **Seal the coal behind its divider**
   Shut the hot side before lifting the flap. The metal partition protects the new growth from the rush of air. *From A leaking pocket*.
5. **Jump inside, climb, Grip**  
   Reach over the stem and tug the latch from the inside. The bag opens into the seam behind the original corridor. *From Lost and found*.

**Prototype test**  
Close the flap while the coal is thawing the ice. Ask what will be in the middle pocket when it opens again.

[Room data](fieldbook/satchel.json) · [Animation](art/plays/satchel.gd)

<a id="twin"></a>

## 17 · The Polite Reflection

Your twin mirrors horizontal movement and jumps whenever it can see you. Behind a screen, it finishes its current motion and waits. It is solid on its own bank. Light through any opening, even a reflection in water, counts as sight.

Visibility is a physical connection. The twin follows observed inputs and otherwise continues its last motion. If a body can hide itself while another observer still has a reflected view, a simple mirror puzzle becomes an exercise in arranging witnesses.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. A formal bow | The twin copied a bow as well as a stride. Other eyes can follow a shared gesture if you give them a clear view. |
| 2. Behind the reed | One hidden shuffle changed the distance between you for every later move. This time stagger the two jump starts. |
| 3. Finish the jump | The twin kept the original arc when you braked behind the screen. Wait until your boots are hidden before pressing Down. |
| 4. A second audience | Still water restored the second sight line. The extra pair of glints belongs to somebody looking back. |
| 5. Let them leave | Even an actor outside the room answered a bow through the wet window. Keep that narrow connection intact. |

### The return · Bow to nobody

Open the submerged third switch with the reflection of a reflection. An empty mask is carved between the paired plates. There is a second set of eyes in the water only when the twin is standing directly above the pool.

**Failed input**  
*Brake in full view*. Both bodies drop short. You needed the twin to keep moving after you stopped. The third pair of eyes stays underwater.

1. **Left to both outer switches**  
   Recreate the first bow. The white masks light and briefly show their reflection at the bottom of the pool. *From A formal bow*.
2. **Hide + shuffle Right alone**  
   Slip behind the low screen without summoning your twin. Set unequal run-up distances to the water. *From Behind the reed*.
3. **Jump Right, brake in cover**  
   Send the far body over the pool. Brake where the reeds hide you and let it finish the arc onto the centre stone. *From Finish the jump*.
4. **Stand still until water clears**  
   A second pale figure appears below the far traveller. The pond is a sight line and another stage. *From A second audience*.
5. **Down through the visible line**  
   Bow while all three faces can see one another. The underwater actor depresses the final mark from underneath. *From Let them leave*.

**Prototype test**  
Use a curtain beside still water. Can players identify the second sight line without reading a caption about the reflection?

[Room data](fieldbook/twin.json) · [Animation](art/plays/twin.gd)

<a id="interval"></a>

## 18 · The Room Between Notes

Hold Hum while a sound passes to learn it. On release, Up replies an octave higher and Down answers low. Echoes travel the actual route to a wall and back. A second impulse can reinforce or cancel the first.

Distance supplies a rest. For an echo with speed v and reflector distance d, the round trip is 2d/v. Longer routes can make a silent space detectable before there is an entrance. Give every relevant beat a visual ring and generous timing tolerance.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. Call and answer | The low note could be held while the original sound faded. Leave enough space for the returning call. |
| 2. Resonant shutter | A second push on an outward swing lifted the shutter. A message returned from the mountain can be reinforced the same way. |
| 3. A measured rest | One beat was a trip to the wall and back. The two floor marks give you a ruler for a room you cannot see. |
| 4. The quiet crossing | A reply in the hollow removed a local wave without silencing its source. The far echo is already travelling on its own. |
| 5. The unheard room | The longest answer came from a chamber beyond the visible wall. Count that extra beat before you reply. |

### The return · Listen to the nest

Make the first moth reply to its own call inside the mountain. A second shell is carved behind the nest. Its return is one beat longer than the room. The low answer must come from beyond the wall.

**Failed input**  
*Answer on the first opening*. The moth lands on your hand as before, ending the exchange. Its echo must hear the high reply before the animal does.

1. **Hold Hum at the low bell**  
   Borrow the opening note. Leave your free hand down so the moth stays near its nest. *From Call and answer*.
2. **Walk to the second stripe**  
   Choose the distance for a full returning beat. The first white line carries the familiar answer to the roost. *From A measured rest*.
3. **Release low in the hollow**  
   Cancel the direct sound at the nest. The returning sound is already beyond the near wall so it survives. *From The quiet crossing*.
4. **Wait one extra beat, Up + Hum**  
   Answer the longer echo, the one that travelled through the mountain. Watch the second shell light behind the stone. *From The unheard room*.
5. **Repeat on the outward swing**  
   Reinforce that far reply. The whole nest swings out like a shutter, revealing a second roost of answering lights. *From Resonant shutter*.

**Prototype test**  
Let players measure an invisible room with three calls. Can they identify its location from the timing alone?

[Room data](fieldbook/interval.json) · [Animation](art/plays/interval.gd)

<a id="dollhouse"></a>

## 19 · A Smaller Inside

Every dollhouse is a working entrance into the matching building. A thing crossing its tiny threshold arrives through the full-size door at room scale. Use the real doorway in reverse to get it back. An object need not be alive.

The threshold, its counterpart and the direction of travel determine scale. Nesting one model inside the other joins two destinations. In a playable version, cap the active return path and render a proxy inside each model to avoid unbounded recursion.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. The parcel test | The crate arrived at full scale through the far house. A large object in the doorway can hold it open for the next arrival. |
| 2. A toy-sized guest | Entry through the big door shrank the mouse. Even an oversized mirror can pass back through the model. |
| 3. A shaft of daylight | A beam crossed the same threshold as a parcel. Each doorway gives it a new width and a new source. |
| 4. A house in a house | An exit pressed against a second entrance let the parcel travel twice. Align the little stripes to connect the two journeys. |
| 5. An impossible tenant | Going out at one scale and coming back at the other made a closed route. The light must finish where it began. |

### The return · The house nobody built

Trace a closed journey of light back to the underside of the original model. A third unpainted stripe on the little roof is visible only in its reflection. The sealed entrance is on the underside of the model itself.

**Failed input**  
*Send both rays toward the river*. The image is bright but open-ended. A model reads a return only if the ray enters its own stripe from the other side.

1. **Send the parcel across again**  
   Use the box to hold the far door open. A low reflected stripe appears on the water just under the model. *From The parcel test*.
2. **Push the large mirror backward**  
   Shrink the full-size mirror by sending it through the real entrance. Set it beneath the little house at the same angle as the stripe. *From A toy-sized guest*.
3. **Turn model toward sun**  
   Pass a small beam through the tiny opening. A larger beam leaves the opposite end and hits the river mirror. *From A shaft of daylight*.
4. **Nest the striped return door**  
   Fit the receiver between reflected ray and little roof. Point its exit at the underside stripe, reversing the earlier outward alignment. *From A house in a house*.
5. **Wait for a complete circuit**  
   The return beam enters the unpainted threshold. Follow the new doorway down into the room containing both models. *From An impossible tenant*.

**Prototype test**  
Offer a ray and a parcel. Once the parcel has made the trip, does the player expect the ray to arrive in the same place?

[Room data](fieldbook/dollhouse.json) · [Animation](art/plays/dollhouse.gd)

<a id="atlas"></a>

## 20 · The Sky Is a Map

Kneel at any landmark and tap Chart to fix its star. Pin two stars to stretch a solid line between them. The sky wraps at its borders and always takes the shorter route. Pinning a third star releases the oldest one.

A pin order is a meaningful choice. Oldest-first eviction lets a player rotate a route about a chosen point. A map that wraps also has useful short paths beyond the visible border. Let the player pan just enough to see the repeated landmark.

| Earlier room | What the player can carry forward |
| --- | --- |
| 1. The survey line | The chart created real ground between the first two points. Which point you mark first will matter after you leave it. |
| 2. The disappearing floor | The far end stayed fixed because the third pin evicted the oldest one. Change endpoints while standing at the joint. |
| 3. A short way west | The shorter way to an edge star passed through the side of the picture. Walk away from the destination to get there. |
| 4. A star below | The underwater star was near the top of the chart through the other edge. Step across only after that short line is solid. |
| 5. The unvisited star | Your position supplied the missing name of a blank room. The underside of the starting icon has no label yet either. |

### The return · The first blank page

Chart the title star by standing behind the very first landmark. The starting tower carries a tiny inverted star under its base. Two torn chart borders meet there. The place is reachable from the opposite corner of the sky.

**Failed input**  
*Mark while travelling upward*. The older anchor falls away too soon. The vertical line vanishes and you cross the corner without anything to stand on.

1. **Chart both survey towers**  
   Restore the first ordinary bridge. Its far endpoint must be the newer mark so it survives the exchange. *From The survey line*.
2. **Cross, Pin the upper edge**  
   Replace the near point at the fixed joint. Ride the changed slope upward to the very top of the chart. *From The disappearing floor*.
3. **Pin submerged tower, step Up**  
   Use the vertical wrap to stand below the waterline at the far border. Wait until your boots are level with the inverted star. *From A star below*.
4. **Pin west mark, walk Right**  
   Let the horizontal line take the short route across the seam. You enter from the left underneath the first tower. *From A short way west*.
5. **Kneel at unmarked star + Chart**  
   Fix the point behind the starting icon. Its outline unfolds into the same six-star arrangement as the route you just took. *From The unvisited star*.

**Prototype test**  
Before allowing a third pin, ask which route will survive. Mark the older endpoint with a worn ring so the player can check that prediction.

[Room data](fieldbook/atlas.json) · [Animation](art/plays/atlas.gd)
