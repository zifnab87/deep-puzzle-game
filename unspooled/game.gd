extends "res://hud.gd"
const Music = preload("res://music.gd")
const SAVE := "user://grove_v1.cfg"
var sound := Music.new()
var testing := false
var queued_jump := false
var menu_index := 0
var leaving := 0.0
var last_room := 0
var intro := 0.0

func _ready():
	setup()
	add_child(sound)
	if not testing:
		var file := ConfigFile.new()
		if file.load(SAVE)==OK:
			beaten = file.get_value("grove","beaten",[])
			petals = file.get_value("grove","petals",[])
			last_room = file.get_value("grove","last",0)
			muted = file.get_value("grove","muted",false)
	sound.muted = muted
	begin(last_room if unlocked(last_room) else 0)

func save():
	if testing: return
	var file := ConfigFile.new()
	file.set_value("grove","beaten",beaten)
	file.set_value("grove","petals",petals)
	file.set_value("grove","last",last_room)
	file.set_value("grove","muted",muted)
	file.save(SAVE)

func begin(index:int):
	h = Walker.new(index)
	room = h.room
	change_sky()
	last_room = index
	menu_index = index
	focus_room = index
	leaving = 0
	queued_jump = false
	dust.clear()
	overlay = ""
	hint_on = false
	hint_id = ""
	tip_time = 0
	intro = 0.36
	burst(player_pos()-Vector2(0,20),JADE)
	save()
	queue_redraw()

func advance():
	if room.id not in beaten: beaten.append(room.id)
	if h.petal and room.id not in petals: petals.append(room.id)
	last_room = mini(room.id+1,World.MAIN-1)
	if room.id==World.MAIN: last_room = World.MAIN
	save()
	sound.chime(room.id>=World.MAIN-1)
	burst(player_pos()-Vector2(0,35),GOLD,48)
	leaving = 1.18
	hint_on = false
	tip_time = 0

func show_tip(s:String,delay:=2.05):
	tip = s
	tip_time = delay

func events():
	for event in h.events:
		var p := player_pos()
		match event:
			"jump":
				sound.note(5,0,-23)
				burst(p,DIM,4)
			"land": sound.note(1,0,-25)
			"all","moth":
				sound.note(7)
				sound.note(9,0.11)
				if event=="all":
					sound.note(11,0.22)
					if room.id!=0: show_tip("The arch is awake. Stand in it and press W.",2.2)
				burst(p-Vector2(0,48),GOLD,22)
			"petal":
				sound.note(6)
				sound.note(10,0.12)
				burst(p-Vector2(0,45),PETAL,24)
				show_tip("Moon petal found. Take it to the arch.")
			"open","close","turn":
				for i in 5: sound.note(2+i if event!="close" else 6-i,i*0.058,-19)
				tip_time = 0
				dust.clear()
			"root": show_tip("Leaves stay in the grove. Move to stone to unfold.")
			"silk": show_tip("Silk needs the thread. Move to stone to fold.")
			"flat": show_tip("Press E on stone to return to the grove.")
			"undo":
				tip_time = 0
				sound.note(3,0,-19)
				dust.clear()
				burst(p-Vector2(0,23),AQUA,10)
			"fall":
				sound.note(2,0,-19)
				sound.note(0,0.07,-20)
			"restore":
				burst(p-Vector2(0,25),JADE)
				show_tip("Back on solid ground. Z undoes a move.",1.5)
	h.events.clear()

func _physics_process(dt:float):
	if overlay!="" or leaving>0: return
	var axis := float(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A))
	h.step(dt,axis,queued_jump)
	queued_jump = false
	events()

func _process(dt:float):
	intro = maxf(0,intro-dt)
	if overlay=="":
		time += dt
		tip_time = maxf(0,tip_time-dt)
		drift(dt)
		if leaving>0:
			leaving -= dt
			if leaving<=0:
				if room.id>=World.MAIN-1: overlay = "ending"
				else: begin(room.id+1)
	var over := target()!=""
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if over else Input.CURSOR_ARROW)
	queue_redraw()

func act(action:String):
	if leaving>0: return
	queued_jump = false
	match action:
		"menu":
			overlay = "" if overlay=="menu" else "menu"
			menu_index = room.id
			focus_room = menu_index
		"map": overlay = "" if overlay=="map" else "map"
		"back": overlay = ""
		"sound":
			muted = not muted
			sound.muted = muted
			save()
			sound.note(8)
		"again": begin(room.id)
		"hint":
			overlay = ""
			hint_on = not hint_on
			tip_time = 0
		"undo":
			h.rewind()
			events()
		"fold":
			if not h.grounded() and h.morph<=0: show_tip("Land on stone to change shape.",1.3)
			else: h.reshape()
			events()
		"use":
			if not h.grounded(): return
			if h.tile==room.arch:
				if h.bits==room.full: advance()
				else: show_tip("Collect every gold moth to open the arch.")
			elif h.tile in room.wheels:
				h.reshape(true)
				events()
		_:
			if action.begins_with("room/"):
				var dest := int(action.substr(5))
				if unlocked(dest): begin(dest)
	queue_redraw()

func _input(e:InputEvent):
	if not h or leaving>0: return
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		pointer = e.position
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var id := target()
			if id!="": act(id)
		return
	if not e is InputEventKey or not e.pressed or e.echo: return
	if e.keycode==KEY_F11:
		var full := DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if e.keycode==KEY_M:
		act("sound")
		return
	if overlay=="ending":
		if e.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_SPACE]: act("menu")
		return
	if e.keycode==KEY_ESCAPE:
		act("back" if overlay!="" else "menu")
		return
	if e.keycode==KEY_TAB:
		act("map")
		return
	if overlay=="map":
		if e.keycode in [KEY_SPACE,KEY_ENTER]: act("back")
		return
	if overlay=="menu":
		match e.keycode:
			KEY_LEFT,KEY_A: menu_index -= 1
			KEY_RIGHT,KEY_D: menu_index += 1
			KEY_DOWN,KEY_S: menu_index += 2
			KEY_UP,KEY_W: menu_index -= 2
			KEY_ENTER,KEY_SPACE: act("room/"+str(menu_index))
		menu_index = clampi(menu_index,0,World.MAIN)
		focus_room = menu_index
		return
	match e.keycode:
		KEY_SPACE,KEY_X: queued_jump = true
		KEY_E,KEY_SHIFT: act("fold")
		KEY_DOWN,KEY_S:
			h.drop()
			events()
		KEY_UP,KEY_W,KEY_ENTER: act("use")
		KEY_R: act("again")
		KEY_Z,KEY_BACKSPACE: act("undo")
		KEY_H: act("hint")

func _draw():
	if not h: return
	buttons.clear()
	landscape()
	display()
	if overlay!="":
		buttons.clear()
		box(0,0,1280,720,Color("060d20d9"))
		if overlay=="map": atlas()
		elif overlay=="menu": rooms()
		else: finale()
	if leaving>0 or intro>0:
		box(0,0,1280,720,Color(INK,clampf(1-leaving*2 if leaving>0 else intro*2,0,1)))
