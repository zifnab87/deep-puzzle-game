extends Node3D
## The two galleries share one game state. Rooms and wall groups may be
## rearranged freely. The family on each cabinet identifies it.

const Cabinet = preload("res://collections/cabinet.gd")
const State = preload("res://catalogue.gd")
var cases := {}
var game: State

func setup(state: State, floors: Array):
	game = state
	for floor in floors:
		index_cabinets(floor)
	assert(cases.size() == game.rules.size())

func index_cabinets(floor: Node3D):
	for node in floor.find_children("*", "Node3D", true, false):
		if node is Cabinet:
			var key: String = node.family
			assert(key not in cases, "Duplicate cabinet " + key)
			cases[key] = node
			node.configure(game.rows[key], game.marks[key])

func register_value(key: String, n: int) -> int:
	var cabinet: Cabinet = cases[key]
	var index := cabinet.order.find(n)
	assert(index >= 0)
	cabinet.extend_to(index)
	cabinet.refresh(game.count(key))
	return index

func tick(dt: float, selected: String, audio):
	for key in cases:
		var cabinet: Cabinet = cases[key]
		cabinet.tick(dt, audio)
		cabinet.highlight(key == selected, game.count(key) == cabinet.order.size(), dt)
