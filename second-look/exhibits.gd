extends RefCounted

# Room title, brief, way to interact, optional hint, principle, observation.
const ROOMS = [
	["The last one", "Give the phone on the gold stand the whole spotlight.",
	"Drag a spare phone to either stock drawer, or click it to put it away.",
	"Only the centre phone should be visible. You can reopen a drawer by clicking it.",
	"Scarcity heuristic", "One phone on show can feel exclusive. Four more are still in the drawers. Empty space draws attention, but how many can you actually buy?"],
	["The broken beam", "Join the two rays in a straight line behind the shutter.",
	"Drag the right ray up or down. Pull the brass handle to inspect the join.",
	"Open the shutter to see through the gap. Adjust the right ray while it is open.",
	"Poggendorff illusion", "The shutter can make a straight diagonal look broken. Cover the middle again and watch the two ends. A ruler beats a guess across a gap."],
	["A good night's sleep","","","","Anchoring",""],
	["Twin suns", "Make the right sun look as big as possible next to the left one.",
	"Drag either set of blue planets up or down. The suns stay the same size.",
	"Try the smallest planets on the right and the largest on the left.",
	"Ebbinghaus illusion", "Small neighbours can make the right sun seem larger. Hide the planets to check. Both gold discs have exactly the same diameter."],
	["The third pour","","","","Decoy effect",""],
	["Night windows", "Find and switch off the two real grey lamps among the crossings.",
	"Click a grey dot that stays when you look directly at it.",
	"Hold C to pull the black shutters away. The real lamps will stay grey.",
	"Hermann grid illusion", "Some people see grey spots away from where they are looking. Looking directly at a crossing can make a phantom vanish. Only two lamps stayed put."],
	["The inspector", "“Every sun has a 2 on the back.” Turn the two tiles that could disprove this.",
	"Each tile has a shape and a number. Click two to test the claim.",
	"A sun with a 3 would break the rule. Which two faces could hide that combination?",
	"Confirmation bias", "Checking the sun feels natural. The 3 matters too, because it can hide a sun. Looking for a counterexample tests a belief more sharply than gathering more matches."],
	["Borrowed light", "Find the exact shade of the gold-marked square inside the shadow.",
	"Click a tile in the shadow. The brass rail lifts both samples into the same light.",
	"Try a pale tile surrounded by dark squares. Compare each sample where the two edges meet.",
	"Checker shadow illusion", "The two samples have identical pixels. Your eyes can discount the apparent shadow and read one as lighter. Separate them again and see if the effect returns."]
]
const Shift = preload("res://shifts.gd")
const COUNT = 28
const CONTACTS = [11,21]
const SOURCE = 9
const TWIN = 21
const WIDTH = 8
const HEIGHT = 5

var shift:Shift
var winning_door := randi_range(0,2)
var index:int
var state:Array
var history:Array = []
var feedback := ""
var solved := false

func _init(room:int):
	index = room
	if Shift.custom(index):
		state = []
		shift = Shift.new(index,state,winning_door)
		return
	state = [
		[0,0,0,0,0], # 0 on show, -1 left, +1 right
		[3,0], # beam offset in notches, shutter open
		[],
		[0,2],
		[],
		[0,0],
		[],
		[-1]
	][room].duplicate()

static func shadow_cell(n:int) -> bool:
	var x := n % WIDTH
	var y := floori(float(n)/WIDTH)
	return x >= 5 - floori(y*0.55) and x <= 6 - floori(y*0.55)

# An unlit board keeps illumination, filmic tone and actual sample values separate.
static func shade(n:int) -> int:
	if n == SOURCE or n == TWIN: return 121
	var pale := (n % WIDTH + floori(float(n)/WIDTH)) % 2 == 1
	if shadow_cell(n):
		if not pale: return 47
		return 150 if n < TWIN else 98
	return 224 if pale else 121

func success() -> bool:
	if shift: return shift.solved
	match index:
		0: return state.count(0) == 1 and state[2] == 0
		1: return state == [0,1]
		3: return state == [2,0]
		5: return state == [1,1]
		6: return state.has(0) and state.has(3)
		7: return state[0] >= 0 and shadow_cell(state[0]) and shade(state[0]) == shade(SOURCE)
	return false

static func listing(i:int) -> Array:
	if i<8: return [ROOMS[i][0],ROOMS[i][4]]
	return Shift.EXTRA[i-8]

func words() -> Array:
	if shift:
		return [shift.name,shift.goal,shift.help,shift.hint,shift.principle,shift.result]
	if index==6:
		var text:Array = ROOMS[6].duplicate()
		text[1] = "The maker says every sun hides a 2. Which tiles would you check before signing?"
		text[2] = "Pick two to audit the batch. Each tile has a shape on one side and a number on the other."
		var first := state
		for attempt in history:
			if attempt.size()==2:
				first = attempt
				text[1] = "Find both tiles that could hide a sun paired with a 3."
				break
		if solved:
			var faces := ["sun","moon","2","3"]
			text[5] = "Your first checks were %s and %s. The 2 can only agree or be irrelevant. The 3 could hide a sun. When testing a hunch, look for evidence that could prove you wrong."%[faces[first[0]],faces[first[1]]]
		return text
	return ROOMS[index]

func undo():
	if history.is_empty(): return
	state = history.pop_back()
	if shift: shift = Shift.new(index,state,winning_door)
	solved = false
	feedback = ""

# All actions have discrete destinations. The renderer interpolates between them.
func act(id:int, value:int = -1) -> bool:
	if solved: return false
	var old := state.duplicate()
	if shift:
		if id<0 or not shift.objects.any(func(spec): return spec[4]==id): return false
		history.append(old)
		state = state.duplicate()
		state.append(id)
		shift = Shift.new(index,state,winning_door)
		solved = shift.solved
		return true
	feedback = ""
	match index:
		0:
			if id == 2: feedback = "The gold stand stays here."
			elif id < 5: state[id] = value if value != 0 else (-1 if id < 2 else 1)
			else:
				var slot := state.rfind(-1 if id == 5 else 1)
				if slot != -1: state[slot] = 0
				else: feedback = "Empty drawer. Drag a spare phone here."
		1:
			if id == 0: state[0] = clampi(value,-4,4)
			else: state[1] = 1 - state[1]
			if state[1] and state[0] != 0: feedback = "Follow the thin ray across the opening."
		3:
			state[id] = (state[id]+1)%3 if value < 0 else clampi(value,0,2)
		5:
			if id in CONTACTS: state[CONTACTS.find(id)] = 1
			else: feedback = "That crossing is clear. Look at another."
		6:
			if state.size() == 2: state.clear()
			if state.has(id): state.erase(id)
			else: state.append(id)
			if state.size() == 2 and not success():
				feedback = "One tile that could break the rule went unchecked. Choose a new pair."
		7:
			if shadow_cell(id):
				state[0] = id if state[0] != id else -1
				if state[0] >= 0 and not success():
					feedback = "The edges differ. Lift another tile, or click the samples to return them."
	if state == old: return false
	history.append(old)
	solved = success()
	return true

func status() -> String:
	if shift: return shift.status
	if feedback != "": return feedback
	match index:
		0: return "%d on display     /     %d in stock drawers" % [state.count(0),5-state.count(0)]
		1: return "Shutter open" if state[1] else "Shutter closed"
		3: return "Left orbit   %s       /       Right orbit   %s" % [["S","M","L"][state[0]],["S","M","L"][state[1]]]
		5: return "%d of 2 lamps out" % state.count(1)
		6: return "%d of 2 tiles selected" % state.size()
		7: return "Look for a match among the ten shaded tiles."
	return ""
