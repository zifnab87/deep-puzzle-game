@tool
extends Node2D
## Only the current family draws. Switching rooms reuses its performer.
const PLAYS := [
	preload("res://art/plays/thread.gd"),
	preload("res://art/plays/down.gd"),
	preload("res://art/plays/aperture.gd"),
	preload("res://art/plays/resonance.gd"),
	preload("res://art/plays/courier.gd"),
	preload("res://art/plays/fold.gd"),
	preload("res://art/plays/silhouette.gd"),
	preload("res://art/plays/waterline.gd"),
	preload("res://art/plays/impulse.gd"),
	preload("res://art/plays/script.gd"),
	preload("res://art/plays/sleep.gd"),
	preload("res://art/plays/sail.gd"),
	preload("res://art/plays/seasons.gd"),
	preload("res://art/plays/names.gd"),
	preload("res://art/plays/frame.gd"),
	preload("res://art/plays/satchel.gd"),
	preload("res://art/plays/twin.gd"),
	preload("res://art/plays/interval.gd"),
	preload("res://art/plays/dollhouse.gd"),
	preload("res://art/plays/atlas.gd"),
]
@onready var landscape = %Landscape
var play
var selected := -1

func _ready():
	if Engine.is_editor_hint():
		stage(0,0,"mill",false)
		seek(0.71)

func stage(family: int, room: int, biome: String, mistake: bool, clue: Array = []):
	if family!=selected:
		if is_instance_valid(play):
			remove_child(play)
			play.queue_free()
		selected = family
		play = PLAYS[family].new()
		play.landscape = landscape
		add_child(play)
	play.room = room
	play.clue = clue
	play.beat = room%5
	play.serial = 5*family+play.beat+1
	play.climate = biome
	play.bad = mistake
	landscape.arrange(play.serial,play.beat,biome)
	play.c = landscape.c
	seek(0)

func seek(progress: float):
	play.t = clampf(progress,0,1)
	play.clock = play.t*6.0
	play.queue_redraw()
