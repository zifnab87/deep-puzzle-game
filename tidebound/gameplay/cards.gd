extends RefCounted

# The illustration index is also the identity of the original Rise and Sink.
# Each physical card keeps its own history even after a graft or reshuffle.
enum { BILL, SHELL, ANCHOR, GULL, KRAKEN, PEARL, LURE, SPIRAL, PYRE, TWINS, EEL, BEACON }
enum { SUN, WAVE, STAR }
const NAMES = ["Marlin", "Scallop", "Iron Root", "Albatross", "Inkling", "Pearl", "Angler",
	"Nautilus", "Fire Ship", "The Twins", "Blood Eel", "Beacon"]
const INK = [SUN, WAVE, STAR, STAR, SUN, WAVE, STAR, WAVE, SUN, STAR, SUN, WAVE]
const SUITS = ["Sun", "Wave", "Star"]
const START = [BILL, SHELL, SPIRAL, ANCHOR, KRAKEN, PEARL, GULL]
const SALVAGE = [LURE, PYRE, TWINS, EEL, BEACON]

static func make(id: int) -> Dictionary:
	return {"id": id, "depth": 0, "graft": -1}

static func sinks(c: Dictionary) -> Array:
	return [c.id] if c.graft < 0 else [c.id, c.graft]

static func rise_text(c: Dictionary) -> String:
	match c.id:
		BILL: return "7 damage"
		SHELL: return "6 guard"
		ANCHOR: return "3 guard • hit = guard"
		GULL: return "5 hit • echo heals 3"
		KRAKEN: return "2 hits of 3"
		PEARL: return "3 guard • heal 3"
		LURE: return "6 hit • always echo"
		SPIRAL: return "%d hit • grows on sink" % (2 + 2 * c.depth)
		PYRE: return "14 hit • cost 3 hull"
		TWINS: return "Copy partner twice"
		EEL: return "4 hit • add 2 rot"
		BEACON: return "5 guard • reflect hit"
	return ""

static func sink_text(id: int, depth: int) -> String:
	match id:
		BILL: return "+2 per hit"
		SHELL: return "+3 guard"
		ANCHOR: return "Double guard"
		GULL: return "Keep riser in hand"
		KRAKEN: return "Add 1 rot"
		PEARL: return "Heal 2"
		LURE: return "+%d per hit" % depth
		SPIRAL: return "+%d guard" % depth
		PYRE: return "Double damage"
		TWINS: return "Repeat Rise"
		EEL: return "Heal for total rot"
		BEACON: return "Guard adds to hits"
	return ""

static func describe(c: Dictionary, past := false) -> String:
	var words = PackedStringArray()
	for effect in sinks(c):
		words.append(sink_text(effect, c.depth if past else c.depth + 1))
	return "  +  ".join(words)

static func notes(c: Dictionary) -> String:
	var facts = []
	match c.id:
		ANCHOR: facts.append("Hits for all guard after bonuses.")
		GULL: facts.append("An echo heals 3 when rising. Its Sink keeps the riser for another turn.")
		KRAKEN: facts.append("Each hit gets its own bonuses. Rot hurts the foe every turn.")
		SPIRAL: facts.append("Each sinking adds 2 to its future hits and 1 to its guard for this voyage.")
		LURE: facts.append("Matches any wake. Sink bonus grows by 1 each sinking.")
		TWINS: facts.append("Copies the other Rise twice, including any cost.")
		PYRE: facts.append("Pays hull even on a killing blow.")
		EEL: facts.append("Rot lasts for this encounter. Healing counts new rot too.")
		BEACON: facts.append("Hits back for the damage you blocked.")
		_: facts.append("Rise with the same suit as the wake to repeat its Sink.")
	if c.graft >= 0:
		facts.append("Also carries %s." % NAMES[c.graft])
	return " ".join(facts)
