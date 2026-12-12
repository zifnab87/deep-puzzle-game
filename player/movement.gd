extends CharacterBody2D

signal motion(cue: String)
const SPEED = 116.0
const CHEST = Vector2(0,-10)
var origin = Vector2.ZERO
var feet: Vector2:
	get: return position - origin
var facing = 1
var grounded = true
var stride = 0.0
var squash = 0.0
var stretch = 0.0
var coyote = 0.0
var buffer = 0.0
var drop = 0.0
var trail = []
var side = 0

func place(offset: Vector2, layer: int, p: Vector2, planted := true) -> void:
	origin = offset
	side = layer
	collision_mask = 1 << side
	position = p + origin
	grounded = planted
	if planted:
		velocity = Vector2.ZERO
	coyote = 0.09 if planted else 0.0
	buffer = 0
	drop = 0
	trail.clear()

func jump(down: bool) -> void:
	if down and grounded:
		drop = 0.16
		grounded = false
		coyote = 0
		velocity.y = 63
	else:
		buffer = 0.13

func tick(dt: float, direction: float, held: bool, spring: bool) -> void:
	buffer -= dt
	drop -= dt
	collision_mask = 0 if drop > 0 else 1 << side
	squash = maxf(0, squash - dt*5.3)
	stretch = maxf(0, stretch - dt*6.5)
	coyote = 0.096 if grounded else coyote - dt
	if direction:
		facing = signi(int(direction))
	velocity.x = move_toward(velocity.x,direction*SPEED,(1090 if grounded else 850)*dt)
	if buffer > 0 and coyote > 0:
		velocity.y = -352 if spring else -244
		stretch = 1
		buffer = 0
		coyote = 0
		grounded = false
		motion.emit("spring" if spring else "jump")
	if not held and velocity.y < -100:
		velocity.y = -100
	velocity.y = minf(345,velocity.y + 600*dt)
	var impact = velocity.y
	move_and_slide()
	if is_on_floor():
		if not grounded and impact > 105:
			squash = clampf(impact/240,0.5,1)
			motion.emit("land")
		stride += absf(velocity.x)*dt*0.29
	grounded = is_on_floor()
	trail.push_front(feet + CHEST)
	if trail.size() > 10:
		trail.pop_back()
