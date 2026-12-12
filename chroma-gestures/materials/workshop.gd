extends "res://materials/craft.gd"

const SAVE = "user://materials.cfg"
var sound = preload("res://voice.gd").new()
var testing := false
var down := Vector2.ZERO
var start_cell := Vector2i.ZERO
var current := Vector2i.ZERO
var drag_delta := Vector2i.ZERO
var active_tool := false
var hovered := Vector2(-1,-1)

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	make_letters()
	if not testing:
		var file := ConfigFile.new()
		if file.load(SAVE)==OK:
			complete = clampi(file.get_value("glass","complete",0),0,R.DATA.size())
			muted = file.get_value("glass","muted",false)
	sound.quiet = testing or muted
	add_child(sound)
	open_room(mini(complete,R.DATA.size()-1))

func save_game():
	if testing: return
	var cfg := ConfigFile.new()
	cfg.set_value("glass","complete",complete)
	cfg.set_value("glass","muted",muted)
	cfg.save(SAVE)

func open_room(i:int):
	if i>complete or i<0 or i>=R.DATA.size(): return
	level = i
	theme((i/3%4)*4+i%3)
	accent = Color(R.COLORS[i/3])
	parts = R.start(i)
	goal = R.target(i)
	saved.clear()
	finished = false
	book = false
	hint = false
	readout_until = 0
	animated = {}
	flash_begin = -4
	play_start = -6
	clear_drag()
	focus_id = -1
	buttons.clear()

func clear_drag():
	preview = {}
	chosen = -1
	drag_delta = Vector2i.ZERO

func cell_at(p:Vector2) -> Vector2i:
	return Vector2i(((p-ORIGIN)/K).floor())

func top_piece(at:Vector2i,lower:bool) -> int:
	var ids := []
	for id in parts.size():
		var p:Dictionary = parts[id]
		if not p.cells.has(at-p.at): continue
		if p.kind in B.TOOLS: ids.append(id)
		elif p.kind=="glass": ids.push_front(id)
		else: ids.insert(1 if ids and parts[ids[0]].kind=="glass" else 0,id)
	if not ids: return -1
	return ids[-1] if lower else ids[0]

func say(text:String):
	readout = text
	readout_until = clock+2.6

func commit(change:Dictionary):
	if change.why:
		say(change.why)
		if change.why!="NO CHANGE":
			flash_begin = clock
			flash_at = change.at
		sound.cue(12,0,-21)
		return
	saved.append(parts)
	animated = change
	animated.old = parts
	animated.active = B.group(change.parts,change.id)
	animated.reflect_id = -1
	animated.axis = 0
	if change.effect=="REFLECT":
		var bed := B.tools_at(change.parts)
		for j in change.parts.size():
			var p:Dictionary = change.parts[j]
			if p.kind not in B.TOOLS and p.at in bed and bed[p.at].kind in ["lens","mirror"] and p.cells!=parts[j].cells:
				animated.reflect_id = j
				animated.axis = bed[p.at].axis
				animated.active = B.group(change.parts,j)
				break
	animation_start = clock
	parts = change.parts
	finished = B.matches(parts,goal)
	flash_begin = -4
	hint = false
	if finished:
		cleared_at = clock
		complete = maxi(complete,level+1)
		save_game()
		play_score(true)
	else:
		var n:int = parts[change.id].cells.get(Vector2i.ZERO,0)
		sound.cue(12+sound.SCALE[n],0,-13)
		if change.effect not in ["MOVE","TURN"]:
			sound.cue(24+sound.SCALE[n],0.105,-17)
			say(change.effect+"   /   "+R.DATA[level][3].to_upper())

func play_score(big:bool):
	var notes := []
	for y in 3:
		for x in 3:
			var at := B.FRAME.position+Vector2i(x,y)
			if at in goal: notes.append(goal[at])
	play_start = clock
	if big: sound.flourish(notes,level==R.DATA.size()-1)
	else:
		for i in notes.size(): sound.cue(12+sound.SCALE[notes[i]],0.115*i,-10)

func undo():
	if chosen>=0:
		clear_drag()
		return
	if not saved: return
	parts = saved.pop_back()
	finished = false
	animated = {}
	focus_id = -1
	readout_until = 0
	flash_begin = -4
	sound.cue(12)

func activate(id:String):
	match id:
		"gestures": get_tree().change_scene_to_file("res://main.tscn")
		"map":
			clear_drag()
			book = not book
			buttons.clear()
		"listen": play_score(false)
		"sound":
			muted = not muted
			sound.quiet = muted
			save_game()
		"hint":
			hint = not hint
			readout_until = 0
		"reset": open_room(level)
		"undo": undo()
		"next":
			if not finished: return
			if level<R.DATA.size()-1: open_room(level+1)
			else: activate("map")
		_:
			if id.begins_with("visit"): open_room(int(id.substr(5)))

func hit(p:Vector2) -> String:
	for id in buttons:
		if buttons[id].has_point(p): return id
	return ""

func simulate(p:Vector2) -> Dictionary:
	var travel := p-down
	var d := Vector2i((travel/K).round())
	var tap := travel.length()<8
	var action := B.act(parts,chosen,d,tap)
	action.tap = tap
	return action

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_F11:
			get_window().mode = Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			return
		if e.keycode==KEY_ESCAPE and chosen>=0: clear_drag(); return
		if e.keycode in [KEY_ESCAPE,KEY_TAB]: activate("map"); return
		if e.keycode==KEY_G: activate("gestures"); return
		if book: return
		match e.keycode:
			KEY_SPACE,KEY_ENTER,KEY_RIGHT: activate("next" if finished else "listen")
			KEY_H: activate("hint")
			KEY_Z: activate("undo")
			KEY_R: activate("reset")
			KEY_M: activate("sound")
		return
	if e is InputEventMouseMotion:
		hovered = e.position
		hover_cell = cell_at(e.position)
		if chosen>=0:
			drag_delta = Vector2i(((e.position-down)/K).round())
			preview = simulate(e.position) if drag_delta!=Vector2i.ZERO else {}
		return
	if not e is InputEventMouseButton: return
	if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:
		if not book: undo()
		return
	if e.button_index!=MOUSE_BUTTON_LEFT: return
	if e.pressed:
		var id := hit(e.position)
		if id:
			activate(id)
			return
		if book or finished: return
		start_cell = cell_at(e.position)
		chosen = top_piece(start_cell,e.shift_pressed)
		if chosen<0: return
		if not B.movable(parts[chosen]):
			say(PROPERTIES[parts[chosen].kind].to_upper())
			clear_drag()
			return
		down = e.position
		animated = {}
		readout_until = 0
		focus_id = chosen
	elif chosen>=0:
		var result := simulate(e.position)
		clear_drag()
		commit(result)
		focus_id = -1

func _process(dt):
	clock += dt
	hovered = get_local_mouse_position()
	hot = hit(hovered)
	hover_cell = cell_at(hovered)
	if chosen<0: focus_id = -1 if book or finished else top_piece(hover_cell,Input.is_key_pressed(KEY_SHIFT))
	var cursor := Input.CURSOR_ARROW
	if hot: cursor = Input.CURSOR_POINTING_HAND
	elif chosen>=0: cursor = Input.CURSOR_DRAG
	elif focus_id>=0 and B.movable(parts[focus_id]): cursor = Input.CURSOR_POINTING_HAND
	Input.set_default_cursor_shape(cursor)
	queue_redraw()

func button(id:String,x:int,y:int,w:int,h:int,title:String,c:Color,enabled:=true):
	if enabled: buttons[id] = Rect2(x,y,w,h)
	var over := enabled and id==hot
	box(x,y+2,w,h,DEEP)
	box(x,y,w,h,c.darkened(0.52) if enabled else STEEL)
	box(x+1,y+1,w-2,h-3,c if over else PANEL if enabled else DEEP)
	label(x+w/2,y+h/2-3,title,INK if over else c if enabled else DIM,1,true)

func _draw():
	if not parts: return
	buttons.clear()
	backdrop()
	box(0,0,640,34,DEEP)
	for i in 8:
		box(12+i*13,23,11,3,TEAL if complete>i*3 else GOLD if i==level/3 else STEEL)
	label(12,9,"CHROMA   /   MATERIALS",HONEY_COLOR)
	label(264,11,R.DATA[level][0],accent,2,true)
	button("sound",394,5,50,22,"M OFF" if muted else "M ON",LILAC)
	button("map",449,5,78,22,"TAB  ROOMS",IVORY)
	button("gestures",532,5,99,22,"G  GESTURES",JADE_COLOR)
	cabinet(13,42,358,251,accent)
	cabinet(440,42,188,251,TEAL if finished else LILAC)
	label(31,56,"%02d   "%(level+1)+R.CHAPTERS[level/3],accent)
	label(304,56,"ROOM %d / 3"%(level%3+1),LILAC,1,true)
	box(27,69,330,1,STEEL)
	label(534,56,"TARGET",PAPER_COLOR,1,true)
	box(454,69,160,1,STEEL)
	board()
	target_art()
	button("listen",466,249,136,26,"PLAY TARGET" if finished else "SPACE  PLAY TARGET",TEAL)
	draw_set_transform(Vector2(148,68),0,Vector2(0.81,0.81))
	musician(clock-play_start<1.6 or chosen>=0)
	draw_set_transform(Vector2.ZERO)
	if finished: victory()
	else: footer()
	if book: gallery()

const PAPER_COLOR = IVORY
const JADE_COLOR = TEAL

func footer():
	var lead := "WORKBENCH"
	var col := accent
	var text:String = R.DATA[level][2]
	if focus_id>=0:
		var p:Dictionary = parts[focus_id]
		lead = NAMES[p.kind]
		col = TINT[p.kind]
		text = PROPERTIES[p.kind]
		if top_piece(hover_cell,true)!=top_piece(hover_cell,false) and chosen<0:
			text = "Hold Shift to reach the lower layer."
	if hint:
		text = R.DATA[level][3]
		lead = "HINT"
	if readout_until>clock: text = readout
	if preview:
		if preview.why:
			lead = "BLOCKED"
			text = preview.why
			col = RED
		else:
			lead = preview.effect
			text = "Release to place. Right click to cancel."
			col = TEAL
	box(0,297,640,23,PANEL)
	label(14,305,lead,col)
	label(364,305,text.to_upper(),IVORY,1,true)
	button("undo",11,326,68,24,"Z  UNDO",IVORY,not saved.is_empty())
	button("reset",85,326,69,24,"R  RESET",IVORY)
	button("hint",160,326,79,24,"H  HIDE" if hint else "H  HINT",GOLD)
	label(440,335,"DRAG TO MOVE    /    TAP TO TURN    /    FIT ALL PIECES IN GOLD",LILAC,1,true)

func victory():
	var t := clock-cleared_at
	if t<1.8:
		for i in 42:
			var pos := Vector2(405,173)+Vector2.from_angle(2.4*i)*(48+i*4)*t+Vector2(0,67*t*t)
			jewel(pos,2,Color(PAINT[i%4+1],clampf(1-t/1.8,0,1)))
	box(0,297,640,63,PANEL)
	label(16,304,"IN TUNE",TEAL,2)
	button("undo",13,325,72,23,"Z  UNDO",IVORY)
	button("reset",91,325,84,23,"R  REPLAY",IVORY)
	buttons["next"] = Rect2(205,304,419,48)
	box(205,308,419,45,BRASS)
	box(205,304,419,45,IVORY if hot=="next" else GOLD)
	var text:String = "ALL 24 COMPLETE" if level==23 else "NEXT   "+R.DATA[level+1][0]
	label(414,312,text,INK,2,true)
	label(414,333,"CLICK OR PRESS SPACE",INK,1,true)

func gallery():
	buttons.clear()
	box(0,0,640,360,Color(DEEP,0.99))
	label(15,13,"THE MATERIALS",GOLD,2)
	label(269,17,"%d / 24 COMPLETE"%complete,LILAC,1,true)
	button("gestures",414,7,111,24,"G  GESTURES",TEAL)
	button("map",534,7,93,24,"TAB  BACK",IVORY)
	for j in 8:
		var y := 42+38*j
		var c := Color(R.COLORS[j])
		label(15,y+12,"%d   "%(j+1)+R.CHAPTERS[j],c)
		for k in 3:
			var i := j*3+k
			var x := 142+k*163
			var id := "visit"+str(i)
			var open := i<=complete
			var title:String = "%02d   "%(i+1)+(R.DATA[i][0] if open else "LOCKED")
			button(id,x,y,157,30,title,c if i<complete else GOLD,open)
			if i<complete: jewel(Vector2(x+9,y+14),2,TEAL)
