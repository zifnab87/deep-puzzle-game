@tool
extends Node3D
## A unit-height row. The cabinet animates the row scale, never its individual cells.

const Slot = preload("res://collections/filed_number.tscn")

@onready var markers: MultiMeshInstance3D = %Vacancies
@onready var numbers: Node3D = %Numbers
var columns := 6
var spacing := 0.62

func _ready():
	if Engine.is_editor_hint():
		configure(6, 6, 0.62)

func configure(count: int, total_columns: int, width: float):
	columns = total_columns
	spacing = width
	var dots := markers.multimesh
	dots.instance_count = count
	for i in count:
		var scale_matrix := Basis.from_scale(Vector3(spacing * 0.09, 0.065, 0.02))
		dots.set_instance_transform(i, Transform3D(scale_matrix, Vector3(slot_x(i), 0.54, 0.49)))

func slot_x(column: int) -> float:
	return (column - (columns - 1) * 0.5) * spacing

func put_number(column: int, value: String, cover: Material, pitch: float) -> Node3D:
	var card := Slot.instantiate() as Node3D
	card.name = "Value_" + value
	numbers.add_child(card)
	card.position = Vector3(slot_x(column), 0.54, 0.60)
	card.get_node("%Cover").material_override = cover
	card.get_node("%Cover").scale.x = spacing
	var label: Label3D = card.get_node("%Value")
	label.text = value
	label.scale.y = 1.0 / pitch
	label.pixel_size = minf(pitch * 0.40, spacing * 0.93 / value.length()) / 53.0
	return card
