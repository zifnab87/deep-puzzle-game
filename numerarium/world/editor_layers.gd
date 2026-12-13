@tool
extends Node
## Select this node in archive.tscn to isolate a floor, art layer or UI.
## These controls never read saved progress or change a running game.

@export_enum("Great Hall", "Observatory", "Both floors") var floor_view := 0:
	set(value):
		floor_view = value
		refresh()
@export_group("3D layers")
@export var architecture := true:
	set(value):
		architecture = value
		refresh()
@export var furniture := true:
	set(value):
		furniture = value
		refresh()
@export var roof := false:
	set(value):
		roof = value
		refresh()
@export var cabinets := true:
	set(value):
		cabinets = value
		refresh()
@export var number_stacks := true:
	set(value):
		number_stacks = value
		refresh()
@export var show_owl := true:
	set(value):
		show_owl = value
		refresh()
@export_group("2D layers")
@export_enum("Game HUD", "Start menu", "Hidden") var interface_view := 0:
	set(value):
		interface_view = value
		refresh()

func _ready():
	# Siblings must finish creating their authored children before this runs.
	refresh.call_deferred()

func refresh():
	if not is_inside_tree() or not Engine.is_editor_hint():
		return
	var halls := [%GreatHall, %Observatory]
	var rooms := [%LowerRoom, %UpperRoom]
	var walls := [%LowerCabinets, %UpperCabinets]
	var piles := [%LowerStacks, %UpperStacks]
	for f in 2:
		halls[f].visible = floor_view == 2 or floor_view == f
		walls[f].visible = cabinets
		piles[f].visible = number_stacks
		rooms[f].visible = architecture
		rooms[f].get_node("%Roof").visible = roof
		rooms[f].get_node("%Furnishings").visible = furniture
	%Constellations.visible = architecture
	var owl := %Hall.get_node("%Pip") as Node3D
	owl.visible = show_owl
	owl.position.y = 5.83 + (12.0 if floor_view == 1 else 0.0)
	%Overlay.visible = interface_view == 0
	%Menu.visible = interface_view == 1

func prepare_for_play():
	# A designer can save the project with any layer isolated.
	for layer in [%LowerRoom,%UpperRoom,%LowerCabinets,%UpperCabinets,
			%LowerStacks,%UpperStacks,%Constellations,%Overlay]:
		layer.visible = true
	%Menu.visible = false
