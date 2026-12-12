extends Node3D
const Rules = preload("res://exhibits.gd")
const Hall = preload("res://hall.gd")
const Models = preload("res://displays.gd")
const Stage = preload("res://stage.gd")
const View = preload("res://view.gd")
const Chimes = preload("res://chimes.gd")
const SAVE := "user://second_look.cfg"

var testing := false
var camera := Camera3D.new()
var ui := View.new()
var music := Chimes.new()
var hall:Hall
var props:Models
var game:Rules
var pointer := Vector2(-1,-1)
var start := Vector2.ZERO
var drag := -1
var hover_text := ""
var time := 0.0
var arrival := 0.0
var leaving := 0.0
var cleared := 0
var hint := false
var book := false
var notes := {}
var review := -1
var credits := false
var lean := 0.0
var zoom := 0.0
var orbiting := false
var solved_for := 0.0

func _ready():
	add_child(camera)
	camera.current = true
	camera.fov = 38.5
	add_child(music)
	var layer := CanvasLayer.new()
	add_child(layer)
	ui.g = self
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not testing:
		var file := ConfigFile.new()
		if file.load(SAVE)==OK:
			cleared = clampi(int(file.get_value("gallery","cleared",0)),0,Rules.COUNT)
			var local_notes = file.get_value("gallery","first_visits",{})
			if local_notes is Dictionary: notes = local_notes
			music.muted = file.get_value("gallery","mute",false)
	open_room(mini(cleared,Rules.COUNT-1))
	if cleared==Rules.COUNT: book = true

func save():
	if testing: return
	var file := ConfigFile.new()
	file.set_value("gallery","cleared",cleared)
	file.set_value("gallery","mute",music.muted)
	file.set_value("gallery","first_visits",notes)
	file.save(SAVE)

func open_room(i:int):
	if hall:
		remove_child(hall)
		hall.queue_free()
	game = Rules.new(i)
	hall = Hall.new()
	add_child(hall)
	hall.build(i)
	props = Stage.new() if game.shift else Models.new()
	hall.add_child(props)
	props.build(game)
	arrival = 0.84
	leaving = 0
	solved_for = 0
	hint = false
	book = false
	credits = false
	lean = 0
	zoom = 0
	cancel()
	reframe()
	review = -1
	ui.page = floori(i/7.0)
	ui.queue_redraw()

func cancel():
	drag = -1
	orbiting = false
	props.compare = false
	hover_text = ""
	props.hover = -1

func reframe():
	var entry := smoothstep(0,0.84,arrival)
	var exit_t := smoothstep(0.1,1.52,leaving)
	var pos := Vector3(lean,3.55+entry*0.4+zoom*0.2,7.5+entry*3.1+zoom)
	camera.position = pos.lerp(Vector3(0,2.4,-5.7),exit_t)
	camera.look_at(Vector3(0,2.1,-0.05).lerp(Vector3(0,2.4,-8.2),exit_t))

func _process(dt:float):
	time += dt
	if book:
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if ui.at(pointer)!="" else Input.CURSOR_ARROW)
	else:
		arrival = maxf(0,arrival-dt)
		if game.solved: solved_for += dt
		if leaving>0:
			leaving += dt
			var lower := -4.4*smoothstep(0.0,0.69,leaving)
			props.position.y = lower
			hall.table.position.y = lower
			if leaving>=1.55:
				if game.index+1==Rules.COUNT:
					credits = true
					book = true
					leaving = 0
					props.position.y = 0
					hall.table.position.y = 0
				else: open_room(game.index+1)
		elif not testing and not orbiting:
			var side := int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
			lean = lerpf(lean,side*1.25,1.0-exp(-6*dt))
		reframe()
		hall.advance(dt,time,game.solved)
		refresh_hover()
		props.update(dt,time,drag,pointer-start)
	ui.queue_redraw()

func pos_of(t:Array) -> Vector2:
	return camera.unproject_position(t[1].to_global(t[2]))

func pick(p:Vector2) -> int:
	if game.solved or book or leaving>0.0 or arrival>0.48: return -1
	var best := INF
	var id := -1
	for t in props.targets:
		if not props.enabled(t[0]): continue
		var point:Vector3 = t[1].to_global(t[2])
		var centre := camera.unproject_position(point)
		var unit := camera.unproject_position(point+camera.global_basis.x).distance_to(centre)
		unit *= t[1].global_basis.x.length()
		var dv := (p-centre)/(Vector2(t[3],t[4])*unit*0.5)
		if absf(dv.x)>1.0 or absf(dv.y)>1.0: continue
		var cost := dv.length_squared()
		if t[0]==40: cost -= 4.0
		if cost<best:
			id = t[0]
			best = cost
	return id

func refresh_hover():
	var button:String = ui.at(pointer)
	var id := pick(pointer) if button=="" else -1
	props.hover = id
	hover_text = ""
	if id>=0 and game.index!=5:
		for t in props.targets:
			if t[0]==id: hover_text = t[5]
	var hand := id>=0 or button!="" or at_door(pointer)
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hand else Input.CURSOR_ARROW)

func at_door(p:Vector2) -> bool:
	return game.solved and not book and leaving==0.0 and Rect2(493,122,294,100).has_point(p)

func act(id:int,value:int=-1):
	if not game.act(id,value): return
	if game.shift:
		if game.shift.tune>=0:
			music.silence()
			var song:Array = [[2,3,2,3,2],[1,1,5,2,3]][game.shift.tune]
			for i in 5: music.note(song[i]+3,i*0.22,-11)
		elif game.index==18: music.note([3,5,8,7,9][id])
		elif game.index==20: music.note(3+int(game.shift.objects[id][1]))
		elif game.index==13 and game.shift.objects.size()==3 and game.shift.objects[1][3]==1: music.note(9)
		else: music.note(4+id%4,0.0,-17)
	else: music.note(4+game.history.size()%4,0.0,-17)
	hint = false
	if game.solved:
		cleared = maxi(cleared,game.index+1)
		if not notes.has(game.index): notes[game.index] = game.words()[5]
		save()
		cancel()
		music.complete(game.index==Rules.COUNT-1)

func drop(p:Vector2):
	var id := drag
	drag = -1
	var motion := p-start
	var tap := motion.length()<8.0
	if game.shift:
		if motion.length()<60: act(id)
		return
	match game.index:
		0:
			if id<5 and not tap and absf(motion.x)<44: return
			act(id,props.slide_value(id,motion))
		1:
			if id==1: act(1)
			elif not tap: act(0,props.slide_value(0,motion))
			else: game.feedback = "Drag the glowing end up or down."
		3: act(id,-1 if tap else props.slide_value(id,motion))
		5,6: act(id)
		7: act(game.state[0] if id==40 else id)

func action(what:String):
	if what.begins_with("notes"):
		review = int(what.substr(5))
		return
	if what in ["prev","more"]:
		ui.page = clampi(ui.page+(1 if what=="more" else -1),0,3)
		return
	if what=="compare":
		props.compare = true
		return
	cancel()
	match what:
		"book":
			if review>=0:
				review = -1
				return
			book = not book
			credits = false
		"mute":
			music.muted = not music.muted
			save()
			music.note(5)
		"reset": open_room(game.index)
		"undo":
			game.undo()
			solved_for = 0
		"hint": hint = not hint
		"next":
			if game.solved and solved_for>0.25: leaving = 0.01
		_:
			if what.begins_with("room"):
				var dest := int(what.substr(4))
				if dest<=cleared and dest<Rules.COUNT: open_room(dest)

func _input(e:InputEvent):
	if not game or leaving>0: return
	if e is InputEventKey and not e.echo:
		if e.keycode==KEY_C:
			props.compare = e.pressed and not book and (game.solved or game.index==5)
			return
		if not e.pressed: return
		match e.keycode:
			KEY_TAB: action("book")
			KEY_ESCAPE:
				if book: action("book")
				elif hint: hint = false
				else: cancel()
			KEY_F11:
				var full := DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
			KEY_M: action("mute")
		if book: return
		match e.keycode:
			KEY_R: action("reset")
			KEY_Z: action("undo")
			KEY_H: action("hint")
			KEY_SPACE,KEY_ENTER: action("next")
	if e is InputEventMouseMotion:
		pointer = e.position
		if orbiting: lean = clampf(lean-e.relative.x*0.008,-1.8,1.8)
	if e is InputEventMouseButton:
		pointer = e.position
		if e.button_index==MOUSE_BUTTON_RIGHT:
			if e.pressed: cancel()
			orbiting = e.pressed
		if e.pressed and not book:
			if e.button_index==MOUSE_BUTTON_WHEEL_UP: zoom = maxf(zoom-0.18,-0.72)
			if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(zoom+0.18,1.2)
		if e.button_index!=MOUSE_BUTTON_LEFT: return
		if e.pressed:
			var button:String = ui.at(pointer)
			if button!="": action(button)
			elif at_door(pointer): action("next")
			elif not book:
				start = pointer
				drag = pick(pointer)
		else:
			if drag>=0: drop(pointer)
			props.compare = false
