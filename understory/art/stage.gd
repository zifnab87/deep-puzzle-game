@tool
extends Node2D
## Only the current family draws. Switching rooms reuses its performer.
const ThreadPlay = preload("res://art/plays/thread.gd")
const Study = preload("res://art/plays/study.gd")
var catalogue: Array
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
		play = ThreadPlay.new() if family==0 else Study.new()
		if family!=0:
			play.family = catalogue[family]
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
