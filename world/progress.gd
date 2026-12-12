extends RefCounted

const SAVE = "user://hushshell.cfg"
var awake = 0
var visited = 0
var room = 0
var side = 0
var secret = false
var muted = false
var low_fx = false
var persistent = true

func lit(index: int) -> bool:
	return (awake & (1 << index)) != 0

func remember(index: int, layer: int) -> void:
	room = index
	side = layer
	visited |= 1 << (index*2 + layer)
	save()

func save() -> void:
	if not persistent:
		return
	var cfg = ConfigFile.new()
	for key in ["awake","visited","room","side","secret","muted","low_fx"]:
		cfg.set_value("game",key,get(key))
	if cfg.save(SAVE) != OK:
		push_warning("Unable to save Hushshell")

func restore() -> void:
	var cfg = ConfigFile.new()
	if not persistent or cfg.load(SAVE) != OK:
		return
	for key in ["awake","visited","room","side","secret","muted","low_fx"]:
		var value = cfg.get_value("game",key,get(key))
		if typeof(value) == typeof(get(key)):
			set(key,value)
	room = clampi(room,0,3)
	side = clampi(side,0,1)
