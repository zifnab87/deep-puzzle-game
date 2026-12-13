extends Node3D
## Horizontal movement and looking share one pose. A guided walk interpolates
## from a captured pose, so it can be interrupted without snapping back.
const State = preload("res://catalogue.gd")
const EDGE := 21.75
const NORMAL_FOV := 63.0

@onready var camera: Camera3D = %PlayerCamera
@onready var table = %CountingTable
var game: State
var testing := false
var observer := Vector3.ZERO
var velocity := Vector3.ZERO
var yaw := 0.0
var pitch := -0.284
var route := {}
var focused_case := ""
var looking := false
var captured := false
var drag_start := Vector2.ZERO
var drag_length := 0.0

func setup(state: State, test: bool):
	game = state
	testing = test
	observer = game.location
	yaw = game.facing.x
	pitch = game.facing.y
	camera.position = observer
	camera.rotation = Vector3(pitch, yaw, 0)
	camera.fov = NORMAL_FOV / game.zoom
	table.setup(camera)

func begin_look(p: Vector2):
	stop()
	looking = true
	drag_start = p
	drag_length = 0.0

func turn(relative: Vector2):
	if not looking:
		return
	drag_length += relative.length()
	if drag_length < 6.0:
		return
	if not captured and not testing:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		captured = true
	focused_case = ""
	var delta := relative * 0.0052 * game.sensitivity * (camera.fov / NORMAL_FOV)
	yaw = wrapf(yaw - delta.x, -PI, PI)
	pitch = clampf(pitch - delta.y, -1.47, 0.86)

func end_look(restore_cursor := true):
	looking = false
	if captured:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if restore_cursor:
			get_viewport().warp_mouse(drag_start)
		captured = false

func framing() -> bool:
	return focused_case != "" and camera.fov > NORMAL_FOV / game.zoom + 0.5

func adjust_zoom(step: int):
	# A manual zoom starts from the actual view, even on a tall cabinet.
	if framing():
		game.zoom = NORMAL_FOV / camera.fov
	focused_case = ""
	game.zoom = clampf(snappedf(game.zoom + step * 0.1, 0.1), 0.7, 1.8) if step else 1.0

func stop():
	route = {}
	velocity = Vector3.ZERO

func start(p: Vector3, angle: float, tilt: float, title: String, tile: int, key: String, held: int):
	focused_case = ""
	stop()
	var goal := Vector3(clampf(p.x,-EDGE,EDGE), observer.y, clampf(p.z,-EDGE,EDGE))
	var speed := 23.0 if game.earned >= 60 else (15.8 if game.earned >= 12 else 12.6)
	var walk_time := observer.distance_to(goal) / speed
	var turn_time := absf(angle_difference(yaw,angle)) / 4.1
	route = {
		"start": observer, "end": goal, "facing": Vector2(yaw,pitch),
		"yaw": angle, "pitch": tilt, "label": title,
		"tile": tile, "key": key, "held": held,
		"time": 0.0, "duration": clampf(maxf(walk_time,turn_time), 0.42, 3.35)
	}

func guided(dt: float) -> Dictionary:
	route.time += dt
	var t: float = minf(1, route.time / route.duration)
	var pan := smoothstep(0.0, minf(1.0, 0.9 / route.duration), t)
	observer = route.start.lerp(route.end, smoothstep(0.0,1.0,t))
	yaw = lerp_angle(route.facing.x, route.yaw, pan)
	pitch = lerpf(route.facing.y, route.pitch, smoothstep(0,1,t))
	if t < 1:
		return {}
	var reached := route
	route = {}
	focused_case = reached.key
	return reached

func move(dt: float, library) -> Dictionary:
	var axis := Vector2.ZERO
	var turn_axis := 0.0
	if not testing:
		axis.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
		axis.y = float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
		axis.y -= float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
		turn_axis = float(Input.is_key_pressed(KEY_LEFT)) - float(Input.is_key_pressed(KEY_RIGHT))
	if axis != Vector2.ZERO or turn_axis != 0 or looking:
		focused_case = ""
		if not route.is_empty():
			stop()
	var reached := {}
	if route.is_empty():
		yaw = wrapf(yaw + turn_axis*dt*2.15, -PI, PI)
		var heading := Vector3(axis.x,0,axis.y).normalized().rotated(Vector3.UP,yaw)
		var speed := 7.3 if game.earned >= 12 else 5.4
		if not testing and Input.is_key_pressed(KEY_SHIFT):
			speed *= 1.75
		var response := 19.0 if heading.is_zero_approx() else 12.0
		velocity = velocity.lerp(heading*speed, 1.0-exp(-response*dt))
		observer += velocity * dt
	else:
		reached = guided(dt)
	observer.x = clampf(observer.x,-EDGE,EDGE)
	observer.z = clampf(observer.z,-EDGE,EDGE)
	var field := NORMAL_FOV / game.zoom
	if focused_case != "":
		var rise := smoothstep(3.9,7.77,library.cases[focused_case].height())
		field = maxf(field, NORMAL_FOV + rise*19.0)
		pitch = lerpf(pitch, lerpf(-0.15,0.135,rise), 1.0-exp(-9*dt))
	camera.fov = lerpf(camera.fov, field, 1.0-exp(-12*dt))
	camera.position = observer
	camera.rotation = Vector3(pitch,yaw,0)
	game.location = observer
	game.facing = Vector2(yaw,pitch)
	return reached
