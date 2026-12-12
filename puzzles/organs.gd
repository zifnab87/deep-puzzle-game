extends Node

signal answered
signal awakened
const BUD = Vector2(310,86)
const BELL = Vector2(203,103)
const EYE = Vector2(120,108)
const HEART = Vector2(138,96)
var left: Vector2
var right: Vector2
var first = false
var second = false
var glare = false
var charge = 0.0
var complete = false

func reset(game) -> void:
	left = game.body.floor_at(game.id,1 if game.id==3 else 0,102)
	right = game.body.floor_at(game.id,0,298)
	first = false
	second = false
	glare = false
	charge = 0
	complete = game.progress.lit(game.id)

func pressure(game, p: Vector2, z: int) -> bool:
	var hare = game.side==z and game.player.grounded and p.distance_to(game.player.feet)<14
	var shell = game.beetle and game.beetle.side==z and game.beetle.touching(p)
	return hare or shell

func evaluate(game, dt: float) -> void:
	var a = first
	var b = second
	var light = game.moth.pos
	match game.id:
		0:
			first = light.distance_to(BUD) < 21
			second = first
		1:
			first = light.distance_to(BELL) < 24
			second = first and game.projects()
		2:
			first = pressure(game,left,0)
			second = pressure(game,right,0)
		3:
			glare = game.projects() and light.distance_to(left)<46
			first = pressure(game,left,1) and not glare
			second = pressure(game,right,0)
	if complete:
		return
	if (first and not a) or (second and not b):
		answered.emit()
	charge = move_toward(charge,1.0 if first and second else 0.0,dt*(1.9 if first and second else 4.0))
	if charge >= 1:
		complete = true
		awakened.emit()
