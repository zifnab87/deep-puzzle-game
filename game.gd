extends Node2D

const Progress = preload("res://world/progress.gd")
const Stage = preload("res://rendering/stage.gd")
const Overlay = preload("res://interface/overlay.gd")
@onready var player = $Hare
@onready var body = $Body
@onready var moth = $Moth
@onready var music = $Sound
@onready var organs = $Organs
var beetle
var progress = Progress.new()
var scene_view = Stage.new()
var hud = Overlay.new()

var id = 0
var side = 0
var time = 0.0
var age = 0.0
var shift = 0.0
var departure = Vector2.ZERO
var pan = 0.0
var previous = Vector2.ZERO
var cursor = Vector2(192,96)
var holding = false
var aperture = 0.0
var pulse = 0.0
var celebration = 0.0
var ending = 0.0
var hint_time = 0.0
var chart = false
var menu = false
var erase_time = 0.0
var start_x = 82.0
var entry_side = 0
var blink = 0.0

func _ready() -> void:
	progress.restore()
	for layer in [scene_view,hud]:
		layer.game = self
		add_child(layer)
	_enter(progress.room,progress.side,82)

func _enter(index: int, layer: int, x: float) -> void:
	previous = body.origin(id)
	pan = float(id != index)
	id = index
	side = layer
	entry_side = side
	start_x = x
	player.place(body.origin(id),side,body.floor_at(id,side,x))
	moth.arrive([Vector2(185,95),Vector2(110,73),Vector2(160,84),Vector2(256,63)][id])
	beetle = null
	if id >= 2:
		beetle = $Beetle
		var z = 1 if id==3 else 0
		beetle.arrive(z,body.tiles(id,z),body.floor_at(id,z,228))
	age = 0
	shift = 0
	holding = false
	aperture = 0
	pulse = 0
	celebration = 0
	hint_time = 0
	blink = 0
	progress.remember(id,side)
	music.set_zone(mini(id,2),progress.muted)
	organs.reset(self)

func _motion(cue: String) -> void:
	music.play(cue)
	if cue=="spring":
		beetle.compression = 1

func _answer() -> void:
	music.play("pin")

func _awaken() -> void:
	progress.awake |= 1 << id
	progress.save()
	celebration = 1
	music.play("bloom")

func projects() -> bool:
	return holding and aperture > 0.55 and moth.pos.distance_to(cursor)<39

func on_shell() -> bool:
	return beetle != null and side==beetle.side and beetle.touching(player.feet) and player.grounded

func _swap() -> void:
	if shift>0.15 or pan>0:
		return
	departure = player.feet
	var next = body.floor_at(id,1-side,departure.x,departure.y)
	if player.grounded and next.y>216:
		return
	side = 1-side
	player.place(body.origin(id),side,next if player.grounded else departure,player.grounded)
	shift = 1
	progress.remember(id,side)
	music.play("in" if side else "out")

func _tap(p: Vector2) -> void:
	holding = true
	cursor = p
	moth.hear(p)
	pulse = 1
	music.play("song")

func passage(destination: int) -> bool:
	if id==3:
		return true
	if destination==0:
		return true
	if destination==3:
		return progress.lit(id)
	return progress.lit(0)

func _vertical() -> void:
	var x = body.THROATS[id%2]
	if absf(x-player.feet.x)>19:
		return
	if passage(id^2):
		_enter(id^2,side,x)
		music.play("gate")
	else:
		music.play("knock")
		blink = 1

func _edges() -> void:
	var x = player.feet.x
	if player.feet.y > 210:
		_enter(id,entry_side,start_x)
		music.play("fall")
		return
	if x>=5 and x<=379:
		return
	var through = (x>379 and id%2==0) or (x<5 and id%2==1)
	if through and passage(id^1):
		_enter(id^1,side,14 if x>379 else 370)
		music.play("gate")
	else:
		if through and blink<=0:
			music.play("knock")
			blink = 1
		player.position.x = body.origin(id).x+clampf(x,5,379)
		player.velocity.x = 0

func _input(event: InputEvent) -> void:
	var key = KEY_NONE
	if event is InputEventKey and event.pressed and not event.echo:
		key = event.keycode
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
		holding = false
	if event is InputEventKey and event.keycode==KEY_X and not event.pressed:
		holding = false
	if key == KEY_F11:
		var full = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if ending > 0:
		if ending>1.8 and key in [KEY_SPACE,KEY_ESCAPE,KEY_ENTER]:
			ending = 0
			_enter(0,0,82)
			pan = 0
		return
	if key == KEY_ESCAPE:
		holding = false
		if chart:
			chart = false
		else:
			menu = not menu
		erase_time = 0
		return
	if key == KEY_M:
		progress.muted = not progress.muted
		music.set_zone(mini(2,id),progress.muted)
		progress.save()
	if key == KEY_F2:
		progress.low_fx = not progress.low_fx
		progress.save()
	if menu:
		return
	if key == KEY_TAB:
		chart = not chart
		holding = false
		return
	if chart or pan>0:
		return
	match key:
		KEY_SPACE, KEY_Z:
			var grid = body.tiles(id,side)
			var floor_cell = grid.local_to_map(player.feet+Vector2(0,2))
			player.jump(Input.is_key_pressed(KEY_S) and grid.get_cell_atlas_coords(floor_cell).y==2)
		KEY_Q, KEY_E: _swap()
		KEY_X: _tap(cursor)
		KEY_W, KEY_UP:
			if id==3 and progress.lit(3) and absf(player.feet.x-organs.HEART.x)<36:
				ending = 0.001
				music.play("sky")
			elif not Input.is_key_pressed(KEY_SHIFT):
				_vertical()
		KEY_R: _enter(id,entry_side,start_x)
	if event is InputEventMouseMotion:
		cursor = event.position
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN: _swap()
			MOUSE_BUTTON_LEFT: _tap(event.position)

func axis(negative: Key,positive: Key) -> float:
	return float(Input.is_key_pressed(positive))-float(Input.is_key_pressed(negative))

func _physics_process(dt: float) -> void:
	time += dt
	music.tick(dt)
	scene_view.queue_redraw()
	hud.queue_redraw()
	if menu:
		erase_time = erase_time+dt if Input.is_key_pressed(KEY_N) else 0.0
		if erase_time>=2:
			progress = Progress.new()
			menu = false
			_enter(0,0,82)
			pan = 0
		return
	if chart:
		return
	if ending>0:
		ending += dt
		return
	pan = maxf(0,pan-dt*3)
	if pan>0:
		return
	age += dt
	blink = maxf(0,blink-dt)
	shift = maxf(0,shift-dt*4.8)
	pulse = maxf(0,pulse-dt*1.6)
	celebration = maxf(0,celebration-dt*0.52)
	var hint = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_key_pressed(KEY_H)
	hint_time = hint_time+dt if hint else 0.0
	var move = axis(KEY_A,KEY_D)
	if Input.is_key_pressed(KEY_SHIFT):
		var aim = Vector2(axis(KEY_LEFT,KEY_RIGHT),axis(KEY_UP,KEY_DOWN))
		cursor = (cursor+aim.normalized()*dt*158).clamp(Vector2(4,4),Vector2(380,212))
	elif move==0:
		move = axis(KEY_LEFT,KEY_RIGHT)
	var jumping = Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_Z)
	player.tick(dt,move,jumping,on_shell())
	_edges()
	_life(dt)

func _life(dt: float) -> void:
	aperture = move_toward(aperture,1.0 if holding else 0.0,dt*3.1)
	if holding:
		moth.hear(cursor)
	moth.tick(dt)
	if beetle:
		beetle.tick(dt,beetle.side==0 or projects(),moth.pos)
	organs.evaluate(self,dt)
	# The spiral's pupil looks back through the same opening from the first second.
	if id==0 and side==1 and projects() and cursor.distance_to(organs.EYE)<13 and not progress.secret:
		progress.secret = true
		progress.save()
		music.play("sky")
		celebration = 1
