@tool
extends Node3D
## Family membership determines addresses. A saved visit order never determines a slot.

const Book = preload("res://numbers.gd")
const Row = preload("res://collections/row.tscn")
const SILL := 1.53
const MAX_RISE := 4.38
const CROWN_BASE := 2.86
const PALETTE := [Color("199188"), Color("c25c3f"), Color("4464ad"), Color("a14c82")]
const ACCENTS := [Color("7dfad5"), Color("ffab7b"), Color("a4caff"), Color("ffafe4")]
const EMBLEMS := ["●","△","□","n³","×","5","2ⁿ","φ","=","pq","pqr",">",
	"4","5","6+","L","C","!","6","Δ","Σ","abc","#","π"]

@export_enum("prime","tri","sq","cube","pronic","pent","two","fibo","perfect","semi","triprime","abundant",
	"four","five","six","lucas","cat","fact","hex","tet","pyramid","sphenic","high","special")
var family := "fibo":
	set(value):
		family = value
		if is_node_ready() and Engine.is_editor_hint():
			preview()

@onready var rails: Node3D = %Rails
@onready var top: Node3D = %Crown
@onready var trays: Node3D = %Rows
@onready var plaque: Label3D = %HighestValue
@onready var counter: Label3D = %Count
@onready var rim: MeshInstance3D = %Rim
@onready var glow: MeshInstance3D = %Glow
@onready var lamp: OmniLight3D = %Warmth

var rows := []
var order := []
var cards := {}
var highest := -1
var extent := 0.0
var duration := 0.3
var cols := 0
var lines := 0
var span := 0.0
var pitch := 0.0
var cover := StandardMaterial3D.new()

func _ready():
	if Engine.is_editor_hint():
		preview()

func preview():
	if family not in Book.HEAD:
		return
	var examples := []
	for n in range(1, Book.LIMIT + Book.SPECIAL.size() + 1):
		if Book.fits(family, n):
			examples.append(n)
	configure(examples, examples.slice(0, mini(examples.size(), 8)))

func tint(part: GeometryInstance3D, color: Color):
	var material := part.material_override.duplicate() as StandardMaterial3D
	material.albedo_color = color
	part.material_override = material

func decorate():
	var index := Book.HEAD.keys().find(family)
	var ink: Color = PALETTE[index % 4]
	var edge: Color = ACCENTS[index % 4]
	var heading: String = Book.HEAD[family][0]
	var rule: String = Book.HEAD[family][1]
	%FamilyTitle.text = heading
	%FamilyTitle.pixel_size = minf(0.348, 3.66 / (heading.length() * 0.83)) / 53.0
	%Rule.text = rule
	%Rule.pixel_size = minf(0.17, 3.68 / (rule.length() * 0.72)) / 53.0
	%Rule.modulate = edge
	%Emblem.text = EMBLEMS[index]
	%Emblem.modulate = edge
	%Emblem.pixel_size = (0.25 if EMBLEMS[index].length() > 2 else 0.36) / 53.0
	tint(%Frame, ink)
	tint(%Enamel, ink.darkened(0.48))
	tint(%Crest, ink.darkened(0.38))
	tint(%Inlay, ink.darkened(0.65))
	tint(rim, edge)
	lamp.light_color = edge
	cover.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cover.albedo_color = ink.darkened(0.27)

func configure(values: Array, saved: Array):
	for row in rows:
		row.free()
	rows.clear()
	cards.clear()
	extent = 0.0
	highest = -1
	decorate()
	order = values.duplicate()
	if family == "special":
		order.sort_custom(func(a, b):
			return float(Book.SPECIAL[a-Book.LIMIT-1][1]) < float(Book.SPECIAL[b-Book.LIMIT-1][1]))
	cols = clampi(ceili(sqrt(order.size() * 0.88)), 3, 22)
	lines = ceili(order.size() / float(cols))
	span = minf(0.88, 3.82 / cols)
	pitch = minf(MAX_RISE / lines, minf(0.84, span * 1.22))
	for n in saved:
		highest = maxi(highest, order.find(n))
	extend_to(highest)
	set_height(rows.size())
	for n in saved:
		show_value(n)
	refresh(saved.size())
	highlight(false, saved.size() == values.size(), 1.0)

func refresh(filled: int):
	counter.pixel_size = (0.129 if order.size() >= 100 else 0.18) / 53.0
	counter.text = "%d / %d" % [filled, order.size()]
	counter.modulate = Color("54edc7") if filled == order.size() else Color("fff3db")

func extend_to(index: int):
	highest = maxi(highest, index)
	plaque.text = "Awaiting first number" if highest < 0 else "Highest    " + Book.face(order[highest])
	var goal := 0 if highest < 0 else 1 + highest / cols
	if goal <= rows.size():
		return
	duration = clampf(1.95 / (goal - extent), 0.082, 0.31)
	while rows.size() < goal:
		var row = Row.instantiate()
		row.name = "Row%02d" % (rows.size()+1)
		trays.add_child(row)
		row.position.y = rows.size() * pitch
		row.visible = false
		row.configure(mini(cols, order.size() - rows.size()*cols), cols, span)
		rows.append(row)

func set_height(amount: float):
	var length := amount * pitch
	rails.visible = length > 0
	rails.scale.y = maxf(0.001, length)
	top.position.y = SILL + length - CROWN_BASE
	for j in range(floori(extent), ceili(amount)):
		var row: Node3D = rows[j]
		row.visible = true
		row.scale.y = pitch * clampf(amount - j, 0.001, 1.0)
	extent = amount

func tick(dt: float, audio):
	if extent >= rows.size():
		return
	var previous := floori(extent)
	set_height(minf(rows.size(), extent + dt / duration))
	var pulse := sin((extent - floorf(extent)) * PI)
	top.position.y += pulse * pitch * 0.066
	rim.scale.y = 0.06 + pulse * 0.067
	if previous < floori(extent):
		audio.shelf_click(floori(extent), rows.size())

func highlight(hovered: bool, full: bool, dt: float):
	var bright := hovered or extent < rows.size()
	rim.visible = bright
	glow.visible = bright or full
	lamp.light_energy = lerpf(lamp.light_energy, 2.4 if bright else 0.39, minf(1,dt*11))

func height() -> float:
	return top.position.y + 4.81

func destination(index: int) -> Vector3:
	var row = rows[index / cols]
	return trays.to_global(Vector3(row.slot_x(index % cols), (index / cols + 0.54) * pitch, 0.60))

func show_value(n: int):
	if n in cards:
		return
	var index := order.find(n)
	var row = rows[index / cols]
	cards[n] = row.put_number(index % cols, Book.face(n), cover, pitch)

func value_at(point: Vector3) -> int:
	var col := floori(point.x / span + cols * 0.5)
	var row := floori((point.y - SILL) / pitch)
	if col < 0 or col >= cols or row < 0 or row >= extent:
		return 0
	var slot := row * cols + col
	if slot >= order.size():
		return 0
	var n: int = order[slot]
	return n if n in cards else 0
