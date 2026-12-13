@tool
extends Node3D
## A visual pile with a separate, stable hit target for mouse picking.
const Layer = preload("res://collections/stack_layer.tscn")
const COLORS := [Color("a03f34"), Color("257568"), Color("384c84"), Color("963e63")]
const LAYER_HEIGHT := 0.194

@export_range(1, 1906) var value := 36:
	set(n):
		value = n
		if is_node_ready():
			rebuild()
@export_range(1, 24) var copies := 5:
	set(count):
		copies = count
		if is_node_ready():
			rebuild()

@onready var tile = %Cover
@onready var hit: Node3D = %RestingHitArea
@onready var layers: Node3D = %Layers
@onready var glow: MeshInstance3D = %Glow
@onready var ring: MeshInstance3D = %Ring
@onready var beacon: Label3D = %Beacon
static var dyes := {}
var height := 0.0
var heat := 0.0
var detail := 0.0

func _ready():
	rebuild()

func rebuild():
	while layers.get_child_count() > copies - 1:
		layers.get_child(-1).free()
	while layers.get_child_count() < copies - 1:
		var j := layers.get_child_count()
		var layer := Layer.instantiate() as Node3D
		layer.name = "Copy" + str(j+1)
		layers.add_child(layer)
		layer.position.y = 0.154 + j * LAYER_HEIGHT
	for j in layers.get_child_count():
		var layer := layers.get_child(j) as Node3D
		layer.rotation.y = 0.057 * sin(value*3.1 + j*4.9)
		var index := (j + value) % COLORS.size()
		if index not in dyes:
			var dye := StandardMaterial3D.new()
			dye.albedo_color = COLORS[index]
			dyes[index] = dye
		layer.get_node("%Binding").material_override = dyes[index]
	height = (copies - 1) * LAYER_HEIGHT
	tile.value = value
	tile.position.y = height + 0.59
	hit.transform = tile.transform
	glow.position.y = 0.53 + height

func display(delta: Vector3, distance: float, dt: float, clock: float, hot: bool, lit: bool):
	visible = detail > 0.0
	if not visible:
		return
	heat = move_toward(heat, 1.0 if hot else 0.0, dt * 8)
	var time := clock * 1.65 + value * 1.83
	var falloff := smoothstep(6.35, 8.44, distance)
	scale = Vector3.ONE * (0.75 - 0.12 * falloff)
	scale.y *= maxf(0.001, detail)
	position.y = -0.07 * (1.0 - detail)
	rotation.y = atan2(delta.x, delta.z)
	var slope := clampf(atan2(delta.y - height - 0.52, distance), 0.59, 1.52)
	slope = lerpf(slope, 1.48, falloff)
	hit.rotation = Vector3(-slope, 0, 0.023 * sin(value * 2.7))
	hit.position.y = height + 0.084 + (cos(slope)*0.55 + sin(slope)*0.16)*0.91
	hit.scale = Vector3.ONE * 0.91
	tile.rotation = hit.rotation
	tile.position.y = hit.position.y + heat*(0.125 + sin(time)*0.019)
	tile.scale = Vector3.ONE * (0.91 + heat*0.09)
	glow.visible = detail > 0.65 and (hot or lit)
	ring.visible = glow.visible
	ring.scale = Vector3.ONE * (0.94 + 0.07*sin(time*2))
	beacon.visible = detail > 0.55 and (hot or lit)
	beacon.position.y = 1.44 + height + sin(time*3)*0.034
