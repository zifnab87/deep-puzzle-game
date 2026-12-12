extends Node

# Authoring utility. Rebuilds the editable Godot TileSets and room scenes
# from the compact terrain sketches. The game never runs this on startup.
const NAMES = ["ear","bells","throat","sleeper"]
const LAYERS = ["Skin","Marrow"]
const SIZE = 8

func _ready() -> void:
	var sets = [_tiles(0),_tiles(1)]
	for index in 4:
		var root = Node2D.new()
		root.name = NAMES[index].capitalize()
		for z in 2:
			var map = TileMapLayer.new()
			map.name = LAYERS[z]
			map.tile_set = sets[z]
			root.add_child(map)
			map.owner = root
			var file = "res://rooms/layouts/%s_%d.txt" % [NAMES[index],z]
			var rows = FileAccess.get_file_as_string(file).strip_edges().split("\n")
			for y in rows.size():
				for x in 48:
					var mark = rows[y][x]
					var kind = "#=^:+*".find(mark)
					if kind >= 0:
						var variant = (x*7 + y*13 + index*5 + x*y)%4
						map.set_cell(Vector2i(x,y),0,Vector2i(variant,kind))
			map.visible = z == 0
		var packed = PackedScene.new()
		assert(packed.pack(root) == OK)
		var err = ResourceSaver.save(packed,"res://rooms/"+NAMES[index]+".tscn")
		assert(err == OK)
		root.free()
	print("Built four chambers from eight editable tile layers")

func _tiles(z: int) -> TileSet:
	var ink = Color("0a071b") if not z else Color("100b2e")
	var rim = Color("ffedba") if not z else Color("a8f3ff")
	var mid = Color("936182") if not z else Color("6765d5")
	var low = Color("391b48") if not z else Color("302967")
	var hot = Color("ff4a38") if not z else Color("ff74d5")
	var glow = Color("6cfadc")
	var image = Image.create(32,48,false,Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = 1325
	for row in 6:
		for col in 4:
			for y in SIZE:
				for x in SIZE:
					var chance = rng.randf()
					var c = ink
					match row:
						0: # porous marrow
							c = low if chance < 0.14 else ink
							if col == 2 and (x + 2*y) % 13 < 2:
								c = low
						1,2: # fossil lip, shelf
							if y == 0: c = rim if chance < 0.76 else glow
							elif y == 1: c = mid if chance < 0.84 else rim
							elif y <= 3: c = low if chance < 0.67 else mid
							elif x in [0,7] and y < 6: c = low
							if row == 2 and y > 3 and absf(x - 3.5) <= (y-3)*0.82:
								c = Color.TRANSPARENT
						3: # enamel descending the wall
							c = low if x in [0,7] else ink
							if x in [1,6]: c = mid if chance < 0.12 else low
							if x in [3,4]: c = low if chance<0.4 else ink
						4: # nerve
							var h = roundi(3+sin(x*TAU/8)*1.6)
							if y == h: c = hot
							elif absi(y-h) == 1: c = low
						5: # shoots
							c = Color.TRANSPARENT
							if x == 3 and y >= 4-col: c = mid
							if x in [2,3,4] and y in [4-col,5-col]: c = glow if col != 2 else hot
					image.set_pixel(col*8+x,row*8+y,c)
	var ts = TileSet.new()
	ts.tile_size = Vector2i(8,8)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0,1 << z)
	var source = TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(image)
	source.texture_region_size = ts.tile_size
	ts.add_source(source,0)
	for row in 6:
		for col in 4:
			var cell = Vector2i(col,row)
			source.create_tile(cell)
			if row in [0,1,2,3,4]:
				var data = source.get_tile_data(cell,0)
				data.add_collision_polygon(0)
				data.set_collision_polygon_points(0,0,PackedVector2Array([Vector2(-4,-4),Vector2(4,-4),Vector2(4,4),Vector2(-4,4)]))
				data.set_collision_polygon_one_way(0,0,row==2)
	var path = "res://tiles/"+LAYERS[z].to_lower()+".tres"
	var err = ResourceSaver.save(ts,path,ResourceSaver.FLAG_CHANGE_PATH)
	assert(err==OK)
	return ResourceLoader.load(path, "TileSet", ResourceLoader.CACHE_MODE_IGNORE)
