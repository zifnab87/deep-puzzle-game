extends Node2D

const INK = Color("100f26")
const BRASS = Color("995337")
const GOLD = Color("ffc362")
const IVORY = Color("fff7cf")
const MINT = Color("7affd9")
const BLUE = Color("6dcafc")
const CORAL = Color("fb5363")
const IRIS = Color("c194ff")
var game
var t: float
var halo: GradientTexture2D

func _ready() -> void:
	var g = Gradient.new()
	g.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0.22), Color(1,1,1,0)])
	g.offsets = PackedFloat32Array([0.0, 0.39, 1.0])
	halo = GradientTexture2D.new()
	halo.gradient = g
	halo.width = 64
	halo.height = 64
	halo.fill = GradientTexture2D.FILL_RADIAL
	halo.fill_from = Vector2(0.5, 0.5)
	halo.fill_to = Vector2(1.0, 0.5)

func box(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), w, h), c)

func dash(a: Vector2, b: Vector2, c: Color, w := 1.0) -> void:
	draw_line(a.round(), b.round(), c, w)

func halo_at(p: Vector2, r: float, c: Color) -> void:
	if not game.progress.low_fx:
		draw_texture_rect(halo, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), false, c)

func diamond(p: Vector2, r: int, c: Color) -> void:
	for dy in range(-r, r+1):
		var dx = r - absi(dy)
		box(p.x - dx, p.y + dy, 2 * dx + 1, 1, c)

func star(p: Vector2, r: float, c: Color) -> void:
	box(p.x-r,p.y,r*2+1,1,c)
	box(p.x,p.y-r,1,r*2+1,c)

func ring(p: Vector2, r: float, c: Color, w := 1.0) -> void:
	draw_arc(p.round(), r, 0, TAU, 32, c, w)

func arrow(p: Vector2, d: Vector2, c: Color) -> void:
	for s in [-1,1]:
		var a = p + d * 2
		var b = p - d * 1.5 + d.orthogonal() * s * 3.5
		dash(a, b, INK, 3)
		dash(a, b, c)
