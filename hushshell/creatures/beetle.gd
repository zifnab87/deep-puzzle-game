extends Node2D

var pos = Vector2.ZERO
var speed = 0.0
var stride = 0.0
var facing = 1
var chasing = false
var compression = 0.0
var side = 0
var bounds = Vector2(60,320)
var track: TileMapLayer

func arrive(layer: int, grid: TileMapLayer, p: Vector2) -> void:
	side = layer
	track = grid
	pos = p
	speed = 0
	chasing = false

func touching(p: Vector2) -> bool:
	return absf(pos.x-p.x)<15 and absf(pos.y-p.y)<9

func tick(dt: float, beam: bool, light: Vector2) -> void:
	var distance = clampf(light.x,bounds.x,bounds.y)-pos.x
	chasing = beam and absf(light.y-pos.y)<51
	if chasing and absf(distance)>2:
		facing = 1 if distance>0 else -1
	speed = move_toward(speed,clampf(distance*6,-68,68) if chasing else 0.0,485*dt)
	var x = pos.x+speed*dt
	var tile = track.get_cell_atlas_coords(track.local_to_map(Vector2(x,pos.y+1)))
	if tile.y in [1,2]:
		pos.x = x
	stride += absf(speed)*dt*0.37
	compression = maxf(0,compression-dt*4.8)
