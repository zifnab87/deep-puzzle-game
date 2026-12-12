extends Node2D

const PRINTS = [preload("res://art/abbot.png"), preload("res://art/siren.png"), preload("res://art/whale.png")]
const TINTS = [Color("ffb060"), Color("a6ffe4"), Color("ffdb88")]
var clock = 0.0
var stage = 0
var flash = 0.0
var swell = 0.0
var veil = GradientTexture2D.new()

func _ready():
	var ramp = Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.32, 0.6, 1.0])
	ramp.colors = PackedColorArray([Color("031017ec"), Color("031017b4"), Color("03101730"), Color("03101700")])
	veil.gradient = ramp
	veil.width = 256
	veil.height = 4
	veil.fill_to = Vector2.RIGHT

func _process(delta):
	clock += delta
	flash = maxf(0, flash - delta * 2.4)
	swell = maxf(0, swell - delta * 1.6)
	queue_redraw()

func _draw():
	var shake = Vector2(sin(clock * 77), cos(clock * 60)) * 4.0 * flash
	var bob = 3.2 * sin(clock * 0.92) - 7 * swell
	draw_texture_rect(PRINTS[stage], Rect2(Vector2(-11, -9 + bob) + shake, Vector2(1302, 741)), false)
	draw_texture_rect(veil, Rect2(0, 0, 835, 720), false)
	# Drifting salt and sparks, deliberately sparse over the print.
	for i in 55:
		var age = fposmod(clock * (0.08 + i % 5 * 0.009) + i * 0.618, 1.0)
		var x = 482 + fposmod(i * 217.1 + age * 97, 800)
		var y = 420 - age * (155 + i % 9 * 37)
		var tint = Color(TINTS[stage], 0.75 * sin(PI * age))
		draw_circle(Vector2(x,y), 0.8 + (i % 3) * 0.36, tint)
	if flash > 0:
		draw_rect(Rect2(0,0,1280,720), Color(TINTS[stage], 0.18 * flash))
	draw_rect(Rect2(0,638,1280,82), Color("031116f6"))
