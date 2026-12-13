@tool
extends Node3D
## A floor owns four movable aisle origins. Its batches share a local index
## with the positions below, so turning a whole aisle keeps the piles aligned.
const PreviewStack = preload("res://collections/number_stack.tscn")
const Book = preload("res://numbers.gd")
const CAPACITY := 960
const COLORS := [Color("199188"), Color("c25c3f"), Color("4464ad"), Color("a14c82")]

@export var first_number := 1
@onready var aisles := [%North, %East, %South, %West]
@onready var covers: MultiMesh = %Stacks.multimesh
@onready var pages: MultiMesh = %Pages.multimesh
@onready var bands: MultiMesh = %Bands.multimesh
var positions := {}

func _ready():
	for batch in [covers, pages, bands]:
		batch.instance_count = mini(CAPACITY, Book.LIMIT + Book.SPECIAL.size() + 1 - first_number)
	var n := first_number
	for aisle in aisles:
		for j in 12:
			var columns := 9 + 2*j
			for i in columns:
				if n > Book.LIMIT + Book.SPECIAL.size():
					break
				var offset := Vector3((i - (columns-1)*0.5)*1.21, 0, -6.21-1.29*j)
				var point := to_local(aisle.to_global(offset))
				positions[n] = point
				if Engine.is_editor_hint():
					editor_stack(n, j, point)
				n += 1

func editor_stack(n: int, row: int, point: Vector3):
	# A live editor preview uses no player data and is never saved as children.
	var count := 0
	for k in Book.HEAD:
		if Book.fits(k,n):
			count += 1
	if row > 0:
		draw_pile(n, count, 0.0, false)
		return
	draw_pile(n, 0, 0.0, false)
	var stack := PreviewStack.instantiate()
	stack.value = n
	stack.copies = count
	stack.name = "Preview" + str(n)
	add_child(stack)
	stack.position = point
	stack.rotation.y = atan2(-point.x, -point.z)
	stack.scale = Vector3.ONE * 0.75

func draw_pile(n: int, count: int, amount: float, lit: bool):
	var j := n - first_number
	if amount >= 1.0 or count == 0:
		for batch in [covers, pages, bands]:
			batch.set_instance_transform(j, Transform3D(Basis.IDENTITY, Vector3(0,-50,0)))
		return
	var h := (0.106 + count*0.085) * (1.0 - amount)
	var pos: Vector3 = positions[n]
	pos.y = h*0.5 + 0.046 - 0.22*amount
	var w := 1.0 - amount
	covers.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3(0.78*w,h,0.78*w)),pos))
	covers.set_instance_color(j, Color("54edc7") if lit else COLORS[(n*13+n/7)%4].darkened(0.29))
	pos.y += h*0.5
	pages.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3(0.76*w,0.06,0.76*w)),pos))
	pos.y += 0.034
	bands.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3(0.74*w,0.02,0.74*w)),pos))
