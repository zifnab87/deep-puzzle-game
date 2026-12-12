extends "res://studio.gd"

const SAVE = "user://gesture_journey.cfg"
var sound = preload("res://voice.gd").new()
var testing := false
var drawing := false

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	make_letters()
	sound.quiet = testing
	add_child(sound)
	if not testing:
		var save := ConfigFile.new()
		if save.load(SAVE)==OK:
			unlocked = clampi(save.get_value("canon","complete",0),0,L.ROOMS.size())
			sound.quiet = save.get_value("canon","quiet",false)
	muted = sound.quiet
	open_room(mini(unlocked,L.ROOMS.size()-1))

func save_game():
	if testing: return
	var save := ConfigFile.new()
	save.set_value("canon","complete",unlocked)
	save.set_value("canon","quiet",sound.quiet)
	save.save(SAVE)

func open_room(i:int):
	if i>unlocked or i<0 or i>=L.ROOMS.size(): return
	index = i
	theme(i)
	room = L.ROOMS[i]
	example = L.route(i)
	target = L.goal(i)
	rack = L.start(i)
	past.clear()
	moves.clear()
	map_open = false
	solved = false
	flash_end = 0
	transition = {}
	celebrate = -5
	stop_drawing()
	clear_selection()
	update_lesson(true)

func stop_drawing():
	drawing = false
	stroke.clear()
	candidate = {}

func say(text:String):
	flash_end = clock+2.6
	message = text

func next_example() -> Dictionary:
	if moves.size()>=example.size(): return {}
	var prefix := Op.process_steps(L.start(index),example,moves.size())
	return example[moves.size()] if prefix==rack else {}

func legal(s:Dictionary) -> bool:
	if not L.available(index,s): return false
	if s.op=="P":
		for prior in moves:
			if prior.op=="P": return false
	return true

func update_lesson(auto_show:bool):
	forms = S.templates(rack,focus)
	hint_line.clear()
	hint_text = ""
	if not auto_show or solved: return
	if index==15: return
	var n := moves.size()
	if index<2 or n==room[5] or (index==6 and n==1) or (index==7 and n==1):
		show_hint()

func show_hint():
	if solved: return
	flash_end = 0
	clear_selection()
	forms = S.templates(rack,focus)
	hint_line.clear()
	var s := next_example()
	if not s:
		say("UNDO THE LAST MOVE TO PICK UP THE TRAIL.   Z")
		return
	if s.area.has_area():
		var b:Dictionary = S.layout(rack)[s.piece]
		var rect := Rect2(b.rect.position+Vector2(s.area.position)*b.k,Vector2(s.area.size)*b.k)
		hint_line = S.arc_line(rect.get_center(),rect.size*0.52,-PI/2,TAU)
		hint_text = "LOOP THE MARKED TILES. RELEASE TO SELECT."
	else:
		for f in forms:
			if f.step!=s or not f.demo: continue
			hint_line = f.path.duplicate()
			if s.op=="X" and s.mode==0 and not S.spiral(f.path): continue
			break
		hint_text = S.TOPIC[s.op]
		if s.op=="J": hint_text = "DRAW FROM B TO A." if s.reverse else "DRAW FROM A TO B."
		if s.op=="X" and s.mode==0: hint_text = "SPIRAL OUT FROM THE CENTER."
		if s.op=="I" and s.mode==1: hint_text = "STITCH A ZIGZAG FROM TOP TO BOTTOM."
	hint_at = clock+0.25

func undo():
	stop_drawing()
	transition = {}
	if focus or pair_pick:
		clear_selection()
	elif past:
		rack = past.pop_back()
		moves.pop_back()
		solved = false
		celebrate = -5
		sound.cue(12)
	flash_end = 0
	update_lesson(false)

func apply_move(s:Dictionary):
	if not legal(s):
		say("ONE CUT PER ROOM. Z TO UNDO." if s.op=="P" and "P" in room[3] else "THAT SIGN ISN'T USED HERE.   H   WATCH A TRAIL")
		return
	if moves.size()>=example.size():
		say("OUT OF MOVES.   Z   UNDO       R   RESET")
		return
	var result := Op.apply(rack,s)
	if not result:
		say("THE PIECES DON'T FIT.   H   WATCH A TRAIL")
		return
	if result==rack:
		say("NO CHANGE. TRY A DIFFERENT PIECE OR DIRECTION.")
		return
	past.append(rack)
	moves.append(s)
	transition = s
	started = clock
	rack = result
	clear_selection()
	flash_end = 0
	solved = rack==target
	if solved:
		celebrate = clock+0.42
		unlocked = maxi(unlocked,index+1)
		save_game()
		var notes := []
		for row in rack[0]:
			for tile_id in row:
				if tile_id!="." and notes.size()<10: notes.append(int(tile_id))
		sound.flourish(notes,index==L.ROOMS.size()-1)
	else:
		sound.cue(12+sound.SCALE[(moves.size()-1)%4+1])
		if moves.size()==example.size(): say("OUT OF MOVES.   Z   UNDO       R   RESET")
	update_lesson(true)

func select_loop(selection:Dictionary):
	if focus and selection.piece!=focus.piece and "J" in room[3]:
		pair_pick = [focus.piece,selection.piece]
		focus = {}
		plus_line = []
		say("DRAW A PLUS BETWEEN THE PIECES TO JOIN.")
		update_lesson(false)
		return
	clear_selection()
	focus = selection
	if index<12: focus.area = Rect2i(Vector2i.ZERO,Op.size_of(rack[focus.piece]))
	sound.cue(24)
	update_lesson(false)
	var s := next_example()
	if s and s.area.has_area() and s.area==focus.area:
		for f in forms:
			if f.demo and f.step==s:
				hint_line = f.path.duplicate()
				hint_at = clock+0.2
				hint_text = S.TOPIC[s.op]
				break

func release():
	var selection := S.circle(stroke,S.layout(rack))
	if selection and not selection.has("invalid") and not S.spiral(stroke):
		select_loop(selection)
		return
	var s := interpret()
	if s: apply_move(s)
	elif pair_pick and stroke.size()>=2 and stroke[0].distance_to(stroke[-1])>=12:
		plus_line = [stroke[0],stroke[-1]]
		say("CROSS YOUR LINE TO COMPLETE THE PLUS.")
	else: say("NO MOVE USED.   H   REPLAY THE TRAIL")

func activate(id:String):
	match id:
		"materials": get_tree().change_scene_to_file("res://materials/workshop.tscn")
		"rooms":
			map_open = not map_open
			stop_drawing()
		"hint": show_hint()
		"undo": undo()
		"reset": open_room(index)
		"next":
			if not solved: return
			if index+1<L.ROOMS.size(): open_room(index+1)
			else: map_open = true
		"sound":
			sound.quiet = not sound.quiet
			muted = sound.quiet
			save_game()
		_:
			if id.begins_with("visit"): open_room(int(id.substr(5)))

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_G: activate("materials"); return
		if e.keycode==KEY_F11:
			get_window().mode = Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			return
		if e.keycode==KEY_ESCAPE and (drawing or focus or pair_pick) and not map_open:
			stop_drawing()
			clear_selection()
			update_lesson(false)
			return
		if e.keycode in [KEY_ESCAPE,KEY_TAB]: activate("rooms"); return
		if map_open: return
		match e.keycode:
			KEY_SPACE,KEY_ENTER,KEY_RIGHT: activate("next")
			KEY_H: activate("hint")
			KEY_Z: activate("undo")
			KEY_R: activate("reset")
			KEY_M: activate("sound")
		return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_RIGHT:
			if not map_open: undo()
			return
		if e.button_index!=MOUSE_BUTTON_LEFT: return
		var id := hit(e.position)
		if id:
			activate(id)
			return
		if map_open or solved or e.position.x>397 or e.position.y<38 or e.position.y>305: return
		drawing = true
		transition = {}
		flash_end = 0
		hint_line.clear()
		stroke = PackedVector2Array([e.position])
	elif e is InputEventMouseMotion and drawing:
		if stroke[-1].distance_to(e.position)>1.5:
			stroke.append(e.position)
			candidate = interpret()
			if candidate and not legal(candidate): candidate = {}
	elif e is InputEventMouseButton and not e.pressed and e.button_index==MOUSE_BUTTON_LEFT and drawing:
		stroke.append(e.position)
		release()
		stop_drawing()

func _process(dt):
	clock += dt
	if transition and clock-started>=0.42: transition = {}
	var p := get_local_mouse_position()
	hot = hit(p)
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hot else Input.CURSOR_CROSS if p.x<397 and not map_open and not solved else Input.CURSOR_ARROW)
	queue_redraw()
