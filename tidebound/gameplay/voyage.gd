extends RefCounted

signal encounter_started(index: int)
signal cast_resolved(result: Dictionary)
signal phase_changed(phase: String)

const C = preload("res://gameplay/cards.gd")
const FOES = ["Captain Vey", "Sister Nacre", "The Gilt King"]
const MINIONS = ["King Crab", "Reef Shark", "Red Coil", "Medusa", "Watcher", "Wisp", "Leviathan", "Doom Bell", "Crown"]
const FORMS = ["CRAB FLEET", "GHOST FLEET", "DROWNED COURT"]
const LIFE = [26, 40, 58]
const BLOWS = [[3, 5, 4, 6], [5, 6, 4, 8], [6, 7, 10, 5]]
const MAX_HULL = 24
const ODDS = 65

var rng = RandomNumberGenerator.new()
var deck = []
var hand = []
var draw_pile = []
var discard = []
var prizes = []
var taken = []
var wake = {}
var phase = "battle"
var stage = 0
var turn = 0
var aim = 1
var hull = MAX_HULL
var life = 0
var rot = 0
var helm = true
var casts = 0
var echoes = 0
var peak = 0

func start(fixed_seed := -1):
	if fixed_seed < 0:
		rng.randomize()
	else:
		rng.seed = fixed_seed
	deck.clear()
	taken.clear()
	prizes.clear()
	for id in C.START:
		deck.append(C.make(id))
	casts = 0
	echoes = 0
	peak = 0
	hull = MAX_HULL
	begin_encounter(0)

func shuffled(cards: Array) -> Array:
	var result = cards.duplicate()
	for i in range(result.size() - 1, 0, -1):
		var j = rng.randi_range(0, i)
		var tmp = result[j]
		result[j] = result[i]
		result[i] = tmp
	return result

func begin_encounter(index: int):
	stage = index
	life = LIFE[stage]
	turn = 0
	aim = 1
	rot = 0
	helm = true
	wake = {}
	hand.clear()
	discard.clear()
	draw_pile = shuffled(deck)
	if index == 0:
		# Teach a guaranteed guard, multi-hit and growth in the opening hand.
		hand = deck.slice(0, 5)
		draw_pile = shuffled(deck.slice(5))
	else:
		refill()
	set_phase("battle")
	encounter_started.emit(index)

func refill():
	while hand.size() < 5:
		if draw_pile.is_empty():
			draw_pile = shuffled(discard)
			discard.clear()
		hand.append(draw_pile.pop_back())

func intent() -> int:
	return threat(0).attack + threat(1).attack + threat(2).attack

# Three enemies strike from the far rail. Break one to intercept its blow.
func threat(slot: int) -> Dictionary:
	var kind = (slot + turn) % 3
	var pressure = BLOWS[stage][turn % 4] + maxi(turn - 7, 0)
	var attacks = [2 + stage, 4 + stage, 1]
	attacks[turn % 3] += pressure - BLOWS[stage][0]
	attacks[turn % 3] = maxi(1, attacks[turn % 3])
	var id = stage * 3 + kind
	return {"id":id, "name":MINIONS[id], "attack":attacks[kind],
		"threshold":[2,7,5][kind] + stage, "bonus":3 if kind == 2 else 0}

func shell(echo: bool) -> int:
	if stage == 1 and not wake.is_empty() and not echo:
		return 4
	return 0

func matches_wake(c: Dictionary) -> bool:
	return not wake.is_empty() and (C.INK[c.id] == C.INK[wake.id] or c.id == C.LURE)

# One evaluation path for both forecasts and casts. Nothing here mutates the run.
func predict(up: Dictionary, down: Dictionary, slot := -1) -> Dictionary:
	var echo = matches_wake(up)
	var next = down.duplicate()
	next.depth += 1
	var sources = [next]
	if echo:
		sources.append(wake)
		if stage == 2:
			sources.append(wake)
	var extra = 0
	var shield = 0
	var guard_factor = 1
	var hit_factor = 1
	var repair = 0
	var leech = 0
	var charge = 0
	var keep = false
	var blight = rot
	var repeats = 1
	for source in sources:
		for id in C.sinks(source):
			match id:
				C.BILL: extra += 2
				C.SHELL: shield += 3
				C.ANCHOR: guard_factor *= 2
				C.GULL: keep = true
				C.KRAKEN: blight += 1
				C.PEARL: repair += 2
				C.LURE: extra += source.depth
				C.SPIRAL: shield += source.depth
				C.PYRE: hit_factor *= 2
				C.TWINS: repeats += 1
				C.EEL: leech += 1
				C.BEACON: charge += 1
	# Twins borrow the actual card after it sinks, so a Nautilus has already grown.
	var body = up
	if up.id == C.TWINS:
		body = next
		repeats *= 2
	var base = 0
	var strikes = repeats
	var cost = 0
	match body.id:
		C.BILL: base = 7
		C.SHELL:
			shield += 6 * repeats
			strikes = 0
		C.ANCHOR: shield += 3 * repeats
		C.GULL:
			base = 5
			if echo:
				repair += 3 * repeats
		C.KRAKEN:
			base = 3
			strikes *= 2
		C.PEARL:
			strikes = 0
			shield += 3 * repeats
			repair += 3 * repeats
		C.LURE: base = 6
		C.SPIRAL: base = 2 + 2 * body.depth
		C.PYRE:
			base = 14
			cost = 3 * repeats
		C.EEL:
			base = 4
			blight += 2 * repeats
		C.BEACON: shield += 5 * repeats
	shield *= guard_factor
	if body.id == C.ANCHOR:
		base = shield
	if body.id == C.BEACON:
		base = mini(shield, intent())
	var damage = maxi(0, (base + extra + charge * shield) * strikes * hit_factor - shell(echo)) + blight
	var target = threat(aim if slot < 0 else slot)
	var broken = damage >= target.threshold
	var incoming = intent()
	if broken:
		incoming -= target.attack
		damage += target.bonus
	var remaining = maxi(0, life - damage)
	var injury = maxi(0, incoming - shield) if remaining > 0 else 0
	var new_hull = maxi(0, mini(MAX_HULL, hull + repair + leech * blight) - cost - injury)
	return {"damage":damage, "guard":shield, "hull":new_hull, "life":remaining,
		"rot":blight, "echo":echo, "keep":keep, "wake":next, "rise":up.id,
		"target":target, "broken":broken, "incoming":incoming, "injury":injury,
		"perfect":shield == incoming and remaining > 0, "change":new_hull - hull}

func cast(a: int, b: int, steer: bool) -> Dictionary:
	if phase != "battle" or a == b or a < 0 or b < 0 or a >= hand.size() or b >= hand.size():
		return {}
	var forced = steer and helm
	var first = forced or rng.randi_range(1, 100) <= ODDS
	var up = hand[a if first else b]
	var down = hand[b if first else a]
	var result = predict(up, down)
	result.aim = aim
	result.row = [threat(0),threat(1),threat(2)]
	result.first = first
	result.steered = forced
	helm = (helm and not forced) or result.perfect
	down.depth += 1
	wake = result.wake
	hull = result.hull
	life = result.life
	rot = result.rot
	turn += 1
	aim = posmod(1 - turn, 3)
	casts += 1
	echoes += int(result.echo)
	peak = maxi(peak, result.damage)
	hand.erase(down)
	discard.append(down)
	if not result.keep:
		hand.erase(up)
		discard.append(up)
	cast_resolved.emit(result)
	if hull <= 0:
		set_phase("lost")
	elif life <= 0:
		if stage == FOES.size() - 1:
			set_phase("won")
		else:
			var pool = []
			for id in C.SALVAGE:
				if not taken.has(id):
					pool.append(id)
			prizes = shuffled(pool).slice(0, 3)
			set_phase("salvage")
	else:
		refill()
	return result

# Only one graft fits on a card. Grafting retains its suit, age and BOTH Sinks.
func salvage(choice: int, host := -1) -> bool:
	if phase != "salvage" or choice < 0 or choice >= prizes.size():
		return false
	if host >= deck.size() or host < -1:
		return false
	var prize = prizes[choice]
	if host == -1:
		deck.append(C.make(prize))
	elif deck[host].graft < 0:
		deck[host].graft = prize
	else:
		return false
	taken.append(prize)
	hull = mini(hull + 5, MAX_HULL)
	begin_encounter(stage + 1)
	return true

func set_phase(value: String):
	phase = value
	phase_changed.emit(value)
