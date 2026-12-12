extends Node2D

const C = preload("res://gameplay/cards.gd")
const ART = preload("res://art/tarot.png")
const PAPER = Color("f6e2b9")
const MILK = Color("fff1d2")
const GOLD = Color("ffc15b")
const BONE = Color("dac5a0")
const LIGHT = Color("8fe2cb")
const RED = Color("ff775b")
const NIGHT = Color("07181c")
const DARK = Color("151918")
const DEEP = Color("06242b")
const INKS = [Color("aa331e"),Color("146965"),Color("935314")]
const BRIGHT = [RED, LIGHT, GOLD]
const CARD_SIZE = Vector2(212, 269)
var title_font = SystemFont.new()
var body_font = SystemFont.new()
var label_font = SystemFont.new()
var pointer = Vector2(-1,-1)
var targets = []

func _ready():
	title_font.font_names = PackedStringArray(["Georgia", "Cambria", "DejaVu Serif"])
	title_font.font_weight = 700
	body_font.font_names = PackedStringArray(["Segoe UI","Arial","DejaVu Sans"])
	label_font.font_names = body_font.font_names
	label_font.font_weight = 700

func write(x, y, value, size, color = PAPER, font = null, width = -1, align = HORIZONTAL_ALIGNMENT_LEFT):
	if font == null:
		font = body_font
	var text = str(value)
	if width > 0:
		while size > 11 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
			size -= 1
	draw_string(font, Vector2(roundf(x),roundf(y)), text, align, width, size, color)

func center(x, y, width, text, size, color = PAPER, font = null):
	write(x, y, text, size, color, font, width, HORIZONTAL_ALIGNMENT_CENTER)

func line(x1, y1, x2, y2, tint, weight = 1.0):
	draw_line(Vector2(x1,y1), Vector2(x2,y2), tint, weight, true)

func diamond(x, y, radius, color):
	draw_colored_polygon(PackedVector2Array([Vector2(x-radius,y), Vector2(x,y-radius), Vector2(x+radius,y), Vector2(x,y+radius)]),color)

func ornament(x, y, r, color):
	for i in 8:
		var dir = Vector2.from_angle(PI * i / 4.0)
		var o = Vector2(x,y)
		var arm = r * (1.0 if i % 2 == 0 else 0.6)
		var cross = dir.orthogonal() * r * 0.14
		draw_colored_polygon(PackedVector2Array([o + cross,o + dir * arm,o - cross]),color)

func suit(x, y, ink, color, r = 9):
	var o = Vector2(x, y)
	match ink:
		C.SUN:
			draw_circle(o,r * 0.49,color)
			for i in 8:
				var dir = Vector2.from_angle(PI * i / 4.0)
				draw_line(o + dir * r * 0.7, o + dir * r * 1.1, color, 1.72, true)
		C.WAVE:
			for j in [-1, 0, 1]:
				var p = o + Vector2(-r, j * r * 0.52)
				var path = PackedVector2Array()
				for i in 13:
					path.append(p + Vector2(i * r / 6.0, sin(i * PI / 6.0) * r * 0.21))
				draw_polyline(path,color,1.8,true)
		C.STAR: ornament(x,y,r * 1.25,color)

func target(box: Rect2, action: String, index := -1):
	targets.append([box, action, index])

func button(box: Rect2, text: String, action: String, primary := false, on := true, index := -1):
	var hot = on and box.has_point(pointer)
	var fg = NIGHT if primary and on else (GOLD if on else Color("8e968f"))
	var bg = (MILK if hot else GOLD) if primary and on else (Color("28413e") if hot else Color("091c22"))
	var edge = GOLD if on else Color("43524d")
	draw_rect(box, bg)
	draw_rect(box, edge, false, 1.3)
	if primary and on:
		draw_rect(box.grow(-4), DARK, false, 1.0)
	for x in [box.position.x,box.end.x]:
		for y in [box.position.y,box.end.y]:
			diamond(x,y,2.1,edge)
	center(box.position.x + 7, box.get_center().y + 6, box.size.x - 14, text, 17 if primary else 15, fg, label_font)
	if on:
		target(box, action, index)

func art(box: Rect2, id: int):
	var cell = ART.get_size() / Vector2(4,3)
	var crop = Rect2(Vector2(id % 4, floori(id / 4.0)) * cell, cell).grow(-4)
	var h = crop.size.x * box.size.y / box.size.x
	crop.position.y += (crop.size.y - h) * 0.42
	crop.size.y = h
	draw_texture_rect_region(ART, box, crop)

func card(pos: Vector2, c: Dictionary, key: int, hot: bool, tag := "", matches := false, tilt := 0.0):
	var ink = C.INK[c.id]
	var accent = INKS[ink]
	var edge = GOLD if not tag.is_empty() else (LIGHT if matches else (MILK if hot else Color("c4a26a")))
	var page = MILK if hot or not tag.is_empty() else PAPER
	var half = CARD_SIZE / 2
	draw_set_transform((pos + half).round(), tilt)
	var rect = Rect2(-half, CARD_SIZE)
	draw_rect(Rect2(-half + Vector2(3,6),CARD_SIZE), Color("000307aa"))
	draw_rect(rect.grow(3 if not tag.is_empty() or matches else 1), edge)
	draw_rect(rect, DARK)
	draw_rect(rect.grow(-2), page)
	draw_rect(rect.grow(-6), DARK, false)
	for x in [-100,100]:
		for y in [-128,128]:
			diamond(x,y,3.8,DARK)
	suit(-82,-111,ink,accent)
	center(-66,-104,132,C.NAMES[c.id],21,DARK,title_font)
	if key > 0:
		center(72,-105,22,key,14,accent,label_font)
	var print_box = Rect2(-97,-92,194,139)
	art(print_box,c.id)
	draw_rect(print_box, DARK, false, 1.6)
	if matches:
		draw_rect(Rect2(-96,-91,61,22),NIGHT)
		center(-96,-75,61,"ECHO",13,LIGHT,label_font)
	if c.depth > 0:
		draw_circle(Vector2(80,30),14,NIGHT)
		draw_arc(Vector2(80,30),12,0,TAU,32,GOLD,1,true)
		center(66,35,28,c.depth,14,PAPER,label_font)
	var joined = c.graft >= 0
	write(-91,71,"RISE",13,Color("9d3320"),label_font)
	write(-48,71,C.rise_text(c),16,DARK,label_font,140)
	line(-92,81,92,81,Color("95734e"))
	write(-91,104,"SINK",13,Color("17615b"),label_font)
	write(-48,104,C.sink_text(c.id,c.depth + 1),16,DARK,label_font,140)
	if joined:
		write(-91,121," +",14,accent,label_font)
		write(-48,121,C.sink_text(c.graft,c.depth + 1),14,accent,label_font,140)
	else:
		line(-45,117,-9,117,accent)
		line(9,117,45,117,accent)
		diamond(0,117,3.6,accent)
	if not tag.is_empty():
		draw_rect(Rect2(-53,-159,106,26),GOLD)
		center(-53,-140,106,tag,15,NIGHT,label_font)
	draw_set_transform(Vector2.ZERO)
