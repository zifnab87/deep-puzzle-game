extends Node

@onready var game = $Game
@onready var g = $Game.g

func _ready():
	g.start(12)
	await capture("opening")
	key(KEY_1)
	key(KEY_2)
	await capture("forecast")
	key(KEY_S)
	key(KEY_SPACE)
	await get_tree().create_timer(1.7).timeout
	assert(g.hull == g.MAX_HULL and g.life == 19 and g.helm)
	await capture("wake")
	key(KEY_TAB)
	await capture("manifest")
	key(KEY_ESCAPE)
	g.life = 1
	key(KEY_2)
	key(KEY_1)
	key(KEY_S)
	key(KEY_ENTER)
	await get_tree().create_timer(1.7).timeout
	assert(g.phase == "salvage")
	key(KEY_1)
	await capture("salvage")
	key(KEY_G)
	key(KEY_3)
	await capture("graft")
	key(KEY_ENTER)
	assert(g.stage == 1 and g.deck[2].graft >= 0)
	await capture("oracle")
	g.begin_encounter(2)
	await capture("whale")
	g.set_phase("won")
	await capture("ending")
	key(KEY_ENTER)
	assert(g.phase == "battle" and g.stage == 0 and g.deck[2].graft == -1)
	print("PASS | keyboard, cast, wake, deck, salvage, graft, all passages and restart")

func key(code):
	var event = InputEventKey.new()
	event.pressed = true
	event.keycode = code
	game.table._unhandled_input(event)

func capture(label):
	await get_tree().create_timer(0.71).timeout
	await RenderingServer.frame_post_draw
	var pic = get_viewport().get_texture().get_image()
	var err = pic.save_png("res://.godot/review_" + label + ".png")
	assert(err == OK)
