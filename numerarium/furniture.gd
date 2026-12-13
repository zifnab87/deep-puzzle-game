extends Node3D
## Batches draw distant stacks. A small moving neighborhood owns the
## interactive models and their stable picking surfaces.
const State = preload("res://catalogue.gd")
const Pile = preload("res://collections/number_stack.tscn")
const DECK := 12.0
const WIDTH := 4.54

@onready var levels := [%LowerStacks, %UpperStacks]
@onready var nearby: Node3D = %Nearby
var game: State
var cam: Camera3D
var library
var ground := {}
# Reuse a model with the same number of layers when an aisle scrolls
# into view. Avoid loading meshes and labels on every grid boundary.
var pool := {}
var pooled := 0
const SPARE_LIMIT := 96
var cells := {}
var homes := {}
var loose := {}
var last_cell := Vector3i(-100,-100,-100)
var target_n := 0
var target_key := ""
var target_value := 0
var highlight := 0

func setup(state: State, camera: Camera3D, cabinets):
	game = state
	cam = camera
	library = cabinets
	for level in levels:
		for n in level.positions:
			var p: Vector3 = level.to_global(level.positions[n])
			homes[n] = p
			var cell := grid_cell(p)
			if not cell in cells:
				cells[cell] = []
			cells[cell].append(n)
			var count := game.pile(n).size()
			if count:
				loose[n] = count
	repaint_piles()

func show_floor():
	nearby.position.y = DECK * game.floor_id
	last_cell = Vector3i(-100,-100,-100)
	stream_near()

func grid_cell(p: Vector3) -> Vector3i:
	return Vector3i(floori(p.x/3),roundi(p.y/DECK),floori(p.z/3))

func far_model(n: int):
	var amount: float = ground[n].detail if n in ground else 0.0
	levels[(n-1)/960].draw_pile(n, loose.get(n,0), amount, n in game.lit)

func repaint_piles():
	for n in game.stock:
		far_model(n)

func retire(n: int):
	var pile = ground[n]
	ground.erase(n)
	pile.hide()
	pile.name = "Spare" + str(pile.get_instance_id())
	if pooled >= SPARE_LIMIT:
		pile.queue_free()
		return
	if pile.copies not in pool:
		pool[pile.copies] = []
	pool[pile.copies].append(pile)
	pooled += 1

func show_stack(n: int):
	var count: int = loose[n]
	var pile
	if count in pool and not pool[count].is_empty():
		pile = pool[count].pop_back()
		pooled -= 1
		pile.heat = 0.0
		pile.detail = 0.0
		pile.value = n
	else:
		pile = Pile.instantiate()
		pile.copies = count
		pile.value = n
		nearby.add_child(pile)
	pile.name = "Stack" + str(n)
	var p: Vector3 = homes[n]
	pile.position = Vector3(p.x,0,p.z)
	ground[n] = pile

func stream_near():
	var here := grid_cell(cam.position)
	if here == last_cell:
		return
	last_cell = here
	for n in ground.keys():
		var offset := grid_cell(homes[n]) - here
		if offset.y != 0 or offset.length_squared() > 14:
			retire(n)
			far_model(n)
	for x in range(-3,4):
		for z in range(-3,4):
			if x*x + z*z > 13:
				continue
			for n in cells.get(here + Vector3i(x,0,z),[]):
				if n in loose and n not in ground:
					show_stack(n)

func restack(n: int):
	if n in ground:
		retire(n)
	var count := game.pile(n).size()
	if count == 0:
		loose.erase(n)
	else:
		loose[n] = count
		var offset := grid_cell(homes[n]) - grid_cell(cam.position)
		if offset.y == 0 and offset.length_squared() <= 14:
			show_stack(n)
	far_model(n)

func animate_tiles(dt: float, clock: float):
	for n in ground:
		var pile = ground[n]
		var delta: Vector3 = cam.position - homes[n]
		var distance := Vector2(delta.x,delta.z).length()
		var detail := 1.0 - smoothstep(7.23,8.44,distance)
		if detail != pile.detail:
			pile.detail = detail
			far_model(n)
		if delta.dot(cam.basis.z) < -1.0:
			pile.visible = false
			continue
		pile.display(delta,distance,dt,clock,n==target_n or n==highlight,n in game.lit)

func clear_target():
	target_n = 0
	target_key = ""
	target_value = 0

func intersect(g:Node3D,direction:Vector3,z:float) -> Vector3:
	var normal := g.global_basis.z.normalized()
	var denom := direction.dot(normal)
	if denom>-0.015: return Vector3(INF,INF,INF)
	var dist := (g.to_global(Vector3(0,0,z))-cam.global_position).dot(normal)/denom
	if dist<=0: return Vector3(INF,INF,INF)
	var local := g.to_local(cam.global_position+direction*dist)
	return Vector3(local.x,local.y,dist)

func aim(p:Vector2):
	clear_target()
	var direction := cam.project_ray_normal(p)
	var closest := INF
	for n in ground:
		if not ground[n].visible or ground[n].detail<0.42: continue
		var q := intersect(ground[n].hit,direction,0.13)
		if absf(q.x)<0.535 and absf(q.y)<0.625 and q.z<closest:
			target_n = n
			closest = q.z
		elif ground[n].copies>1:
			var spine := intersect(ground[n],direction,0.43)
			if absf(spine.x)<0.56 and spine.y>0.04 and spine.y<ground[n].height+0.23 and spine.z<closest:
				target_n = n
				closest = spine.z
	if target_n>0: return
	# Far stacks are instanced geometry. Query just the grid cells crossed
	# by the pointer at stack height so they can be collected too.
	if direction.y< -0.035:
		var distance := (cam.position.y-game.floor_id*DECK-0.31)/-direction.y
		var cell := grid_cell(cam.position+direction*distance)
		for a in range(-1,2):
			for b in range(-1,2):
				for n in cells.get(cell+Vector3i(a,0,b),[]):
					if (n in ground and ground[n].detail>=0.42) or n not in loose: continue
					var bounds := AABB(homes[n]-Vector3(0.39,0,0.36),Vector3(0.78,0.2+loose[n]*0.085,0.72))
					var hit = bounds.intersects_ray(cam.position,direction)
					if hit!=null and cam.position.distance_to(hit)<closest:
						target_n = n
						closest = cam.position.distance_to(hit)
	for k in game.floor_rules():
		var q := intersect(library.cases[k],direction,0.67)
		if absf(q.x)<WIDTH*0.51 and q.y>0.04 and q.y<library.cases[k].height() and q.z<closest:
			target_key = k
			target_n = 0
			target_value = library.cases[k].value_at(q)
			closest = q.z
