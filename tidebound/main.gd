extends Node

const Voyage = preload("res://gameplay/voyage.gd")
var g = Voyage.new()
@onready var table = $Table
@onready var cabin = $Cabin
@onready var duel = $Duel

func _ready():
	table.g = g
	table.command.connect(act)
	g.encounter_started.connect(on_passage)
	g.cast_resolved.connect(on_cast)
	g.start()

func on_passage(index):
	cabin.set_form(index)
	duel.deal(true)
	table.view = ""
	table.picks.clear()
	table.steer = false
	table.age = 0.0
	table.report_time = 0.0
	table.choice = -1
	table.host = -1
	table.focus = 0

func act(action: String, index: int = -1):
	if not table.rolling.is_empty():
		return
	if action == "mute":
		table.muted = not table.muted
		AudioServer.set_bus_mute(0,table.muted)
		return
	if action == "back" or action == "deck":
		if table.view != "":
			table.view = ""
		elif action == "deck":
			table.view = "deck"
		else:
			table.picks.clear()
			table.steer = false
		return
	if table.view == "deck":
		if action == "pick" and index >= 0 and index < g.deck.size():
			table.focus = index
		elif action == "go":
			table.view = ""
		return
	if table.view == "graft":
		if action == "pick" and index >= 0 and index < g.deck.size() and g.deck[index].graft < 0:
			table.host = index
		elif action == "go" and table.host >= 0:
			g.salvage(table.choice,table.host)
		return
	if g.phase in ["won","lost"]:
		if action == "go":
			g.start()
		return
	if g.phase == "salvage":
		if action == "pick" and index in [0,1,2]:
			table.choice = index
		elif action == "go" and table.choice >= 0:
			g.salvage(table.choice)
		elif action == "graft" and table.choice >= 0:
			table.view = "graft"
			table.host = -1
		return
	if action == "aim" and index in [0,1,2]:
		g.aim = index
		table.report_time = 0.0
		return
	var picks = table.picks
	if action == "pick" and index >= 0 and index < g.hand.size():
		if picks.has(index):
			picks.erase(index)
			table.steer = false
		else:
			if picks.size() == 2:
				picks.pop_back()
			picks.append(index)
		table.report_time = 0.0
	elif picks.size() == 2:
		match action:
			"swap": picks.reverse()
			"steer": table.steer = not table.steer and g.helm
			"go":
				table.before = g.hand.duplicate(true)
				g.cast(picks[0], picks[1], table.steer)

func on_cast(result):
	table.rolling = result
	table.age = 0.0
	await get_tree().create_timer(0.45).timeout
	if result.damage:
		cabin.recoil = minf(1,0.3 + result.damage / 14.0)
	if result.broken:
		duel.impact(result.aim)
	await get_tree().create_timer(0.29).timeout
	if result.life > 0:
		cabin.strike = 1.0
	await get_tree().create_timer(0.43).timeout
	table.rolling = {}
	duel.deal(false)
	table.report = result
	table.report_time = 2.4
	table.picks.clear()
	table.age = 0.0
	table.steer = false
