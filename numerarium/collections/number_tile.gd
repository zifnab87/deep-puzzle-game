@tool
extends Node3D
## Shared between a stack's exposed tile, hand pickups and shelf deliveries.
const Book = preload("res://numbers.gd")
const DYES := [Color("bb3e39"), Color("347880"), Color("8b4759"), Color("48538f"), Color("358064")]

static var materials := {}

@export_range(1, 1906) var value := 36:
	set(number):
		value = number
		if is_node_ready():
			paint()

func _ready():
	paint()

func paint():
	var face := Book.face(value)
	%Numeral.text = face
	%Numeral.pixel_size = minf(0.45, 0.87 / face.length()) / 53.0
	var index := (value * 31 + value / 4) % DYES.size()
	if index not in materials:
		var material := StandardMaterial3D.new()
		material.albedo_color = DYES[index]
		materials[index] = material
	var dye: Material = materials[index]
	%Binding.material_override = dye
	%Seal.material_override = dye
	%Line.material_override = dye
