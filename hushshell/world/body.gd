extends Node2D

const WIDTH = 384
const HEIGHT = 216
const TITLES = ["COILED EAR","BELL GARDEN","WINDPIPE","SLEEPER"]
const THROATS = [204,220]
const FOSSIL = [preload("res://art/fossil.png"),preload("res://art/marrow.png")]
var films = []

static func origin(index: int) -> Vector2:
	return Vector2((index % 2)*WIDTH, floori(index/2.0)*HEIGHT)

func tiles(index: int, side: int) -> TileMapLayer:
	return get_child(index).get_child(side)

func floor_at(index: int, side: int, x: float, y := 210.0) -> Vector2:
	var grid = tiles(index,side)
	var best = 500.0
	for j in 27:
		var cell = Vector2i(clampi(floori(x/8.0),0,47),j)
		var tile = grid.get_cell_atlas_coords(cell)
		if tile.y in [1,2] and absf(j*8-y) < absf(best-y):
			best = j*8
	return Vector2(x,best)

func _ready() -> void:
	# Physics uses the original TileMapLayers. Capture their visible tiles just
	# once so the lens and overview sample the exact same level at tiny cost.
	modulate.a = 0.0
	for z in 2:
		var plane = SubViewport.new()
		plane.size = Vector2i(768,432)
		plane.disable_3d = true
		plane.render_target_update_mode = SubViewport.UPDATE_ONCE
		plane.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		add_child(plane)
		var world_art = TextureRect.new()
		world_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		world_art.texture = FOSSIL[z]
		world_art.size = plane.size
		world_art.modulate = Color("a7a3b8")
		plane.add_child(world_art)
		for index in 4:
			var grid = tiles(index,z)
			grid.show()
			var copy = grid.duplicate()
			copy.collision_enabled = false
			copy.position = origin(index)
			plane.add_child(copy)
		films.append(plane.get_texture())
