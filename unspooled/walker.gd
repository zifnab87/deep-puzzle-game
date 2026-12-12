extends RefCounted
const World = preload("res://world.gd")
const STEP := 1.0/120.0
const SPEED := 335.0
const G := 1440.0
const POWER := 552.0
const EDGE := World.W/2+6
const DURATION := 0.62
var room:World
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var facing := 1
var tile := -1
var feet := -1
var bits := 0
var petal := false
var line := false
var angle := 0
var previous_line := false
var previous_angle := 0
var morph := 0.0
var before := Vector2.ZERO
var coyote := 0.0
var jump_buffer := 0.0
var squash := 0.0
var anim := 0.0
var memory := []
var camera := Vector2.ZERO
var old_camera := Vector2.ZERO
var fell := 0.0
var events := []

func _init(id:int):
	room = World.new(id)
	tile = room.nest
	facing = 1 if room.coords[tile].x<room.n/2 else -1
	reset_feet()

func location(i:int) -> Vector2:
	return room.pos(i,line,angle)

func grounded() -> bool:
	return feet>=0 and morph<=0 and fell<=0

func framing(at:Vector2,flat:bool) -> Vector2:
	if flat:
		var end := (room.n*room.n-1)*World.W
		return Vector2(clampf(at.x,396.0,end-396.0),-94)
	var x := clampf(at.x,World.DX*1.5,World.DX*(room.n-2.5))
	var y := clampf(at.y,-World.DY*(room.n-2.5),-World.DY*1.5)
	var rise := maxf(0.0,-at.y-World.DY*(room.n-1))
	y -= smoothstep(0,99,rise)*84.0
	return Vector2(x,y-4)

func reset_feet():
	pos = location(tile)
	feet = tile
	vel = Vector2.ZERO
	fell = 0.0
	coyote = 0.1
	jump_buffer = 0
	morph = 0
	camera = framing(pos,line)
	old_camera = camera
	previous_line = line
	previous_angle = angle

func remember():
	memory.append([tile,bits,petal,line,angle,facing])
	if memory.size()>256: memory.pop_front()

func rewind():
	if not grounded() or memory.is_empty():
		reset_feet()
	else:
		var old:Array = memory.pop_back()
		tile = old[0]
		bits = old[1]
		petal = old[2]
		line = old[3]
		angle = old[4]
		facing = old[5]
		reset_feet()
	events.append("undo")

func reshape(turn:=false):
	if not grounded(): return
	if turn and not tile in room.wheels: return
	if not tile in room.stone:
		events.append("root" if tile in room.roots else "silk")
		return
	remember()
	previous_line = line
	previous_angle = angle
	before = pos
	old_camera = camera
	if turn: angle = (angle+1)%4
	else: line = not line
	pos = location(tile)
	camera = framing(pos,line)
	vel = Vector2.ZERO
	jump_buffer = 0
	morph = DURATION
	events.append("turn" if turn else ("open" if line else "close"))

func drop():
	if not grounded(): return
	if line:
		events.append("flat")
		return
	feet = -1
	coyote = 0
	jump_buffer = 0
	pos.y += 3
	vel.y = 95

func touch(i:int):
	if feet<0:
		squash = 0.13
		events.append("land")
	if tile!=i:
		remember()
		tile = i
		var b := room.take(i,bits)
		if bits!=b:
			bits = b
			events.append("all" if bits==room.full else "moth")
		if tile==room.petal and not petal:
			petal = true
			events.append("petal")
	feet = i
	vel.y = 0
	pos.y = location(i).y
	coyote = 0.105

# One-way platforms. Look for the first top crossed by the feet this tick.
func step(dt:float,axis:float,jump:bool):
	if morph>0:
		morph = maxf(0,morph-dt)
		return
	if fell>0:
		fell -= dt
		if fell<=0:
			reset_feet()
			events.append("restore")
		return
	squash = maxf(0,squash-dt)
	if jump: jump_buffer = 0.14
	else: jump_buffer = maxf(0,jump_buffer-dt)
	if feet>=0: coyote = 0.105
	else: coyote = maxf(0,coyote-dt)
	if jump_buffer>0 and coyote>0:
		jump_buffer = 0
		coyote = 0
		feet = -1
		vel.y = -POWER
		events.append("jump")
	if axis!=0: facing = 1 if axis>0 else -1
	vel.x = move_toward(vel.x,axis*SPEED,dt*(3700.0 if feet!=-1 else 2900.0))
	vel.y = minf(vel.y+dt*G,990)
	var last := pos
	pos += vel*dt
	var land := -1
	var height := INF
	var distance := INF
	if vel.y>=0:
		for i in room.tiles:
			if not room.floor_at(i,line): continue
			var p := location(i)
			if p.y<last.y-0.01 or p.y>pos.y: continue
			var dx := absf(pos.x-p.x)
			if dx>EDGE or p.y>height or (p.y==height and dx>=distance): continue
			land = i
			height = p.y
			distance = dx
	if land>=0:
		touch(land)
		anim += absf(vel.x)*dt*0.056
	else: feet = -1
	var target := framing(pos,line)
	camera = camera.lerp(target,1.0-exp(-dt*9.5))
	if not line: camera.y = minf(camera.y,pos.y+225.0)
	if pos.y>(248 if line else 108):
		fell = 0.28
		events.append("fall")
