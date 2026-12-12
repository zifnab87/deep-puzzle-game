extends "res://lab.gd"
const Sound = preload("res://audio.gd")
const SAVE := "user://sumworks_v1.cfg"
const SPEEDS = [1,3,8]
var plant:F
var future:F
var level := 0
var cleared := []
var layouts := {}
var undo_log := []
var armed := ""
var drag := -1
var press := Vector2.ZERO
var hover := -1
var focus := -1
var held_tool := false
var accumulator := 0.0
var speed := 0
var paused := false
var catalog := false
var hint := false
var info := false
var notice := ""
var notice_for := 0.0
var fanfare := 0.0
var audio := Sound.new()
var testing := false
var path_preview := []
var ghost_cell := -1
var hovered_belt := -1

func _ready():
	setup_art()
	add_child(audio)
	var id := 0
	if not testing:
		var file := ConfigFile.new()
		if file.load(SAVE)==OK:
			cleared = file.get_value("game","cleared",file.get_value("game","complete",[]))
			layouts = file.get_value("game","layouts",{})
			audio.muted = file.get_value("game","mute",false)
			id = file.get_value("game","last",0)
			if not available(id): id = 0
	open_level(id)

func available(id:int) -> bool:
	return id in [0,6,11,C.FREE] or (id>=0 and id<C.FREE and (id in cleared or id-1 in cleared))

func save():
	layouts[level] = plant.blueprint()
	if testing: return
	var file := ConfigFile.new()
	file.set_value("game","layouts",layouts)
	file.set_value("game","cleared",cleared)
	file.set_value("game","last",level)
	file.set_value("game","mute",audio.muted)
	file.save(SAVE)

func open_level(id:int):
	if not available(id): return
	level = id
	lab = false
	divisors.clear()
	test_a = 0
	test_b = 0
	index_n = 15 if level in C.MIXED else 5
	plant = F.new(id)
	if layouts.has(id): plant.restore(layouts[id])
	catalog = false
	info = false
	hint = false
	paused = false
	notice_for = 0
	focus = -1
	undo_log.clear()
	cancel()
	updated()
	if level==0 and plant.kind.size()==2: armed = "scale"

func updated():
	future = plant.forecast()
	fanfare = 0
	accumulator = 0
	ghost_cell = -1
	save()
	queue_redraw()

func cancel():
	drag = -1
	armed = ""
	held_tool = false
	path_preview = []
	ghost_cell = -1

func toast(s:String):
	notice = s
	notice_for = 2.4

func edit(before:Array,ok:bool):
	if not ok:
		if plant.message!="": toast(plant.message)
		return
	notice_for = 0
	undo_log.append(before)
	if undo_log.size()>64: undo_log.pop_front()
	audio.note(4+plant.kind.size()%4,0,-18)
	updated()

func run_tick():
	if not plant.busy: return
	var n := plant.shipped.size()+plant.rounds.size()
	plant.step()
	if plant.won:
		if not level in cleared: cleared.append(level)
		save()
		fanfare = 1.8
		audio.complete(level==C.FREE-1)
	elif plant.shipped.size()+plant.rounds.size()>n and speed!=2:
		audio.note(3+n%5,0,-24)

func _process(dt:float):
	if not catalog and not info and not lab:
		clock += dt
		notice_for = maxf(0,notice_for-dt)
		fanfare = maxf(0,fanfare-dt)
		if not paused and plant.busy:
			accumulator += dt*SPEEDS[speed]*3.8
			while accumulator>=1.0 and plant.busy:
				accumulator -= 1
				run_tick()
			if not plant.busy: accumulator = 0
	hover = cell_at(pointer)
	hovered_belt = -1
	if hover>=0 and (not hover in plant.kind or outside_machine(pointer,hover)):
		hovered_belt = belt_near(pointer)
	if drag>=0 and hover!=ghost_cell:
		ghost_cell = hover
		path_preview = plant.route(drag,hover)
	var clickable := target(pointer)!="" or (not catalog and not info and not lab and (hover in plant.kind or hover>=0 and armed!=""))
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if clickable else Input.CURSOR_ARROW)
	queue_redraw()

func outside_machine(p:Vector2,cell:int) -> bool:
	var relative := (p-point(cell)).abs()
	return maxf(relative.x,relative.y)>33

func belt_near(p:Vector2) -> int:
	for i in range(plant.links.size()-1,-1,-1):
		var route:Array = plant.links[i].route
		for j in range(1,route.size()):
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p,point(route[j-1]),point(route[j])))<=14: return i
	return -1

func command(id:String):
	if lab or id=="lab":
		cancel()
		lab_command(id)
		return
	if id.begins_with("part/"):
		var k := id.substr(5)
		cancel()
		armed = k
		held_tool = true
		focus = -1
		return
	cancel()
	if id.begins_with("job/"):
		open_level(int(id.substr(4)))
		return
	match id:
		"guide":
			var wire := guided_belt()
			if wire.size()==2: wire_to(wire[0],wire[1])
		"catalog": catalog = not catalog
		"help": info = not info
		"next":
			if plant.won: open_level(level+1)
		"hint": hint = not hint
		"sound":
			audio.muted = not audio.muted
			save()
			audio.note(6)
		"pause": paused = not paused
		"step":
			paused = true
			accumulator = 0
			run_tick()
		"speed": speed = (speed+1)%3
		"replay":
			plant.restart()
			paused = false
			updated()
		"clear":
			var before := plant.blueprint()
			plant = F.new(level)
			focus = -1
			edit(before,true)
			if level==0: armed = "scale"
		"undo":
			if not undo_log.is_empty():
				plant.restore(undo_log.pop_back())
				focus = -1
				updated()
			else: toast("No earlier build on this visit.")
		"turn":
			if focus in plant.kind:
				var previous := plant.blueprint()
				edit(previous,plant.adjust(focus))

func put_part(cell:int):
	var was := plant.blueprint()
	var ok := plant.place(cell,armed)
	if ok:
		focus = cell
		if not Input.is_key_pressed(KEY_SHIFT): armed = ""
	edit(was,ok)

func mouse_down(p:Vector2,right:bool):
	var cell := cell_at(p)
	if right:
		if catalog or info or lab:
			lab = false
			catalog = false
			info = false
		elif armed!="" or drag>=0: cancel()
		elif cell>=0 and outside_machine(p,cell) and belt_near(p)>=0:
			var previous := plant.blueprint()
			edit(previous,plant.cut(belt_near(p)))
		elif cell in plant.kind:
			if cell in plant.fixed: toast("Fixed terminal. Remove its belt instead.")
			else:
				var previous := plant.blueprint()
				edit(previous,plant.remove(cell))
				focus = -1
		elif cell>=0:
			var i := belt_near(p)
			if i>=0:
				var previous := plant.blueprint()
				edit(previous,plant.cut(i))
		return
	press = p
	var id := target(p)
	if id!="":
		command(id)
		return
	if lab and level in C.MIXED and Rect2(135,209,530,350).has_point(p):
		index_n = clampi(roundi((p.x-157)/8.0),0,60)
	if catalog or info or lab: return
	if cell in plant.kind:
		cancel()
		focus = cell
		if not plant.kind[cell] in F.DOCK:
			drag = cell
			ghost_cell = -1
		return
	if cell>=0 and armed!="":
		put_part(cell)
	elif cell>=0: focus = -1

func mouse_up(p:Vector2):
	var cell := cell_at(p)
	if held_tool:
		held_tool = false
		if cell>=0 and armed!="" and not cell in plant.kind: put_part(cell)
		return
	if drag==-1: return
	var from := drag
	drag = -1
	path_preview = []
	if cell==from:
		if press.distance_to(p)<10 and not cell in plant.fixed:
			var before := plant.blueprint()
			edit(before,plant.adjust(cell,-1 if Input.is_key_pressed(KEY_SHIFT) else 1))
	elif cell>=0:
		wire_to(from,cell)

func wire_to(from:int,cell:int):
	var before := plant.blueprint()
	var ok := plant.connect_cells(from,cell,true,true)
	if ok: focus = from if plant.kind[cell] in F.DOCK else cell
	edit(before,ok)

func source_of(cell:int) -> int:
	if plant.incoming[cell].is_empty(): return -1
	return plant.links[plant.incoming[cell][0]].a

# Pick the connected doubler first. The guide never overrides a working build.
func guided_scale() -> int:
	var best := -1
	var rank := 0
	for cell in plant.kind:
		if plant.kind[cell]!="scale": continue
		var score := 5 if plant.param[cell]==0 else 1
		if source_of(29)==cell: score += 2
		if source_of(cell)==20: score += 1
		if score>rank:
			best = cell
			rank = score
	return best

func guided_belt() -> Array:
	if level!=0 or future.won: return []
	var cell := guided_scale()
	if cell<0: return []
	if source_of(cell)!=20: return [20,cell]
	if source_of(29)!=cell: return [cell,29]
	return []

func status(cell:int) -> String:
	var k:String = plant.kind[cell]
	if k in ["rival","mine"]: return ""
	if k!="delay" and plant.incoming[cell].size()<plant.capacity(cell):
		return "NEED B" if k=="mix" and not plant.incoming[cell].is_empty() else "NO INPUT"
	for i in plant.incoming[cell]:
		if future.recent[plant.links[i].a].is_empty(): return "NO FEED"
	if not k in F.DOCK and plant.outgoing[cell].is_empty(): return "NO BELT"
	return ""


func _input(e:InputEvent):
	if not plant: return
	if e is InputEventMouseMotion:
		pointer = e.position
		if lab and level in C.MIXED and e.button_mask & MOUSE_BUTTON_MASK_LEFT and Rect2(135,209,530,350).has_point(pointer):
			index_n = clampi(roundi((pointer.x-157)/8.0),0,60)
	if e is InputEventMouseButton:
		pointer = e.position
		if e.pressed and e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			mouse_down(pointer,e.button_index==MOUSE_BUTTON_RIGHT)
		elif not e.pressed and e.button_index==MOUSE_BUTTON_LEFT: mouse_up(pointer)
	if not e is InputEventKey or not e.pressed or e.echo: return
	if e.keycode==KEY_L and not info and not catalog:
		command("lab")
		return
	if e.keycode==KEY_ESCAPE:
		lab = false
		catalog = false
		info = false
		cancel()
		return
	if e.keycode==KEY_TAB:
		lab = false
		info = false
		command("catalog")
		return
	if catalog or info or lab: return
	match e.keycode:
		KEY_SPACE: command("pause")
		KEY_RIGHT: command("step")
		KEY_H: command("hint")
		KEY_M: command("sound")
		KEY_Z: command("undo")
		KEY_R: command("replay")
		KEY_F: command("speed")
		KEY_ENTER: command("next")
		KEY_F11:
			var full := DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		_:
			var j:int = e.keycode-KEY_1
			if j>=0 and j<9 and j<C.LEVELS[level][3].size():
				command("part/"+C.LEVELS[level][3][j])
				held_tool = false

func _draw():
	if not plant: return
	buttons.clear()
	landscape()
	draw_factory()
	header()
	palette()
	inspector()
	if lab:
		draw_lab(level,plant)
	elif catalog:
		buttons.clear()
		contracts()
	elif info:
		buttons.clear()
		manual()

func header():
	box(0,0,1280,68,BLACK)
	box(0,67,1280,3,BORDER)
	cog(Vector2(41,33),16,HONEY,clock*0.25)
	label(69,43,"SUMWORKS",27,TEXT,heavy)
	box(243,16,2,36,BORDER)
	label(264,28,"LINE  %02d    /    %02d"%[mini(level+1,18),18] if level!=C.FREE else "UNRESTRICTED",14,MINT,mono)
	label(264,51,C.LEVELS[level][0],20,TEXT,heavy,false,211)
	btn("undo",489,15,68,38,"Undo")
	btn("clear",564,15,67,38,"Clear")
	btn("replay",643,15,85,38,"Restart")
	btn("pause",735,15,80,38,"Play" if paused else "Pause",MINT)
	btn("step",822,15,62,38,"Step")
	btn("speed",891,15,57,38,str(SPEEDS[speed])+"x",HONEY)
	btn("sound",966,15,76,38,"Muted" if audio.muted else "Sound")
	btn("help",1049,15,68,38,"Help")
	btn("catalog",1125,15,133,38,"Contracts",TEXT)

func draw_factory():
	if level==0:
		tutorial()
	var offset := 0.0 if not plant.busy else (plant.tick+accumulator)*8
	for i in plant.links.size():
		var edge:Dictionary = plant.links[i]
		var ink := MINT
		if plant.kind[edge.b]=="mix" and plant.incoming[edge.b].find(i)==1: ink = LILAC
		if edge.b==49: ink = ROSE
		if hovered_belt==i: ink = HONEY
		var fed:bool = not future.recent[edge.a].is_empty()
		if not fed and hovered_belt!=i: ink = STEEL
		belt(edge.route,ink,fmod(offset,16.0) if fed else 0.0)
	if drag>=0 and hover>=0 and hover!=drag:
		var col := MINT if plant.validate(drag,hover,true)=="" else (ROSE if hover in plant.kind else HONEY)
		belt(path_preview,col,fmod(clock*35,16.0),true)
	for crate in plant.moving:
		var progress:float = (plant.tick+accumulator-crate[2])/float(crate[3]-crate[2])
		payload(plant.links[crate[0]].route,progress,crate[1])
	if hover>=0 and armed!="" and not hover in plant.kind:
		var p := point(hover)
		frame(p.x-38,p.y-38,76,76,Color("28494b"),MINT)
		machine(p,armed,0,true)
	for cell in plant.kind:
		var k:String = plant.kind[cell]
		var p := point(cell)
		var pulse:bool = plant.hits.get(cell,-2)==plant.tick
		var reject:bool = plant.rejects.get(cell,-2)==plant.tick
		machine(p,k,plant.param[cell],pulse,cell==hover or cell==drag,plant.fault==cell or reject)
		if k=="mix":
			for j in plant.incoming[cell].size():
				var path:Array = plant.links[plant.incoming[cell][j]].route
				var flag := p+p.direction_to(point(path[-2]))*33
				box(flag.x-7,flag.y-8,14,16,MINT if j==0 else LILAC)
				label(flag.x,flag.y+5,"A" if j==0 else "B",13,BLACK,mono,true)
		if k in ["north","south","rival","ship","mine"] and (level==0 or plant.links.is_empty() or cell==hover) and not cell+10 in plant.kind:
			var tag_name:String = {"ship":"DISPATCH","mine":"COUNTER","north":"MILL A","south":"MILL B","rival":"RIVAL"}[k]
			frame(p.x-37,p.y+34,74,21,BLACK,accent(k).darkened(0.35))
			label(p.x,p.y+49,tag_name,13,accent(k),mono,true)
		if focus==cell and hover!=cell:
			box(p.x-18,p.y+31,36,3,HONEY)
		var state := status(cell)
		var room:bool = not (cell-10) in plant.kind
		if state!="" and not plant.won and not k in F.DOCK:
			box(p.x+23,p.y-30,8,8,ROSE)
		if not reject and (room or cell==hover):
			if not plant.recent[cell].is_empty() and (cell in [hover,focus] or (room and not k in F.DOCK and k!="mine")):
				frame(p.x-35,p.y-56,70,23,BLACK,accent(k))
				label(p.x,p.y-39,C.fmt(plant.recent[cell][-1]),15,TEXT,mono,true,65)
			elif state!="" and not plant.won and (not k in F.DOCK or not plant.links.is_empty()):
				frame(p.x-36,p.y-56,72,23,BLACK,ROSE)
				label(p.x,p.y-39,state,14,ROSE,mono,true,68)
		if reject:
			label(p.x,p.y-36,"OUT",14,ROSE,mono,true)
	if fanfare>0.0:
		for j in 35:
			var a := TAU*j/35
			var speed_px := (1.8-fanfare)*(40+j%5*21)
			var pos := point(19 if C.strategic(level) else 29)+Vector2.from_angle(a)*speed_px
			if pos.x<858 and pos.y>80 and pos.y<580: spark(pos,HONEY if j%2==0 else MINT,3)
	var note := ""
	if notice_for>0: note = notice
	elif drag!=-1:
		note = "Drag to a machine to lay a belt"
		if hover in plant.kind and hover!=drag:
			note = plant.validate(drag,hover,true)
			if note=="":
				note = "Release to replace the input" if plant.capacity(hover)==1 and source_of(hover)>=0 else "Release to connect"
	elif armed!="" and hover>=0 and not hover in plant.kind and plant.insertion_index(hover,armed)>=0:
		note = "Click to insert "+C.PARTS[armed][0]+" into this belt"
	elif armed!="" and level!=0: note = "Place "+C.PARTS[armed][0]+" on a free pad   /   Esc cancels"
	elif hovered_belt>=0: note = "Right-click to cut this belt"
	elif level in [8,9] and plant.links.is_empty(): note = "No counter here. A memory supplies its own first crate."
	if note!="":
		var y := 541 if hover<50 else 112
		frame(207,y,476,32,BLACK,BORDER)
		label(445,y+22,note,16,HONEY if notice_for>0 else TEXT,heavy,true,460)

func tutorial():
	if future.won: return
	var target_cell := guided_scale()
	if target_cell<0:
		var p := point(24)
		if plant.links.is_empty():
			frame(p.x-37,p.y-37,74,74,Color("3a493e"),HONEY)
			label(p.x,p.y+8,"x2",21,HONEY,mono,true)
		var line := "Click the gold pad to install a Scale" if armed!="" else "Choose Scale below, then click the gold pad"
		if not plant.links.is_empty(): line = "Drop a Scale onto the belt to double each crate"
		frame(183,152,530,49,BLACK,BORDER)
		drone(Vector2(214,175),clock)
		label(465,183,line,18,TEXT,heavy,true,455)
		return
	var wire := guided_belt()
	var ends := wire if not wire.is_empty() else [target_cell]
	for cell in ends:
		var p := point(cell)
		frame(p.x-37,p.y-37,74,74,Color("3a493e"),HONEY)
	if wire.is_empty() or drag!=-1: return
	var a := point(wire[0])
	var b := point(wire[1])
	var t := clampf(fmod(clock*0.52,1.3),0.0,1.0)
	var pos := a.lerp(b,t)+Vector2(0,-68-38*sin(PI*t))
	if minf(a.y,b.y)<213: pos.y += 175
	drone(pos,clock)
	arrow(pos+pos.direction_to(b)*21,pos.direction_to(b),HONEY)

func guidance():
	var cell := guided_scale()
	var wire := guided_belt()
	label(162,644,"FIRST SHIFT   /   "+("PLACE" if cell<0 else ("TUNE" if wire.is_empty() else "CONNECT")),15,MINT,mono)
	if cell<0:
		label(162,671,"Counter makes 1, 2, 3…   Scale doubles each number.",18)
		label(162,696,"You can also place Scale directly on an existing belt.",16,MUTED,regular)
	elif wire.is_empty():
		label(162,673,"Click the highlighted Scale until it reads x2.",18)
		label(162,696,"Each click changes its multiplier. Shift-click goes backwards.",16,MUTED,regular)
	else:
		var title := "Scale "+C.symbol("scale",plant.param[cell])
		var feed:bool = wire[0]==20
		var text := "Drag from Counter to "+title if feed else "Drag from "+title+" to Dispatch"
		label(162,672,text,18,TEXT)
		var replace := source_of(wire[1])>=0
		var why := "Scale needs numbers from Counter." if feed else "Send the result to Dispatch to fill the order."
		if replace: why = "This replaces the current input. Z undoes it."
		label(162,697,why,16,MUTED,regular)
		btn("guide",602,639,237,50,"Connect input" if feed else "Connect output",TEXT,true)

func palette():
	box(0,608,867,112,BLACK)
	box(0,606,867,3,BORDER)
	var tools:Array = C.LEVELS[level][3]
	var w := mini(123,floori(836.0/tools.size()))
	for j in tools.size():
		var k:String = tools[j]
		var x := 17+w*j
		var r := Rect2(x,621,w-7,85)
		buttons["part/"+k] = r
		var lit := armed==k
		var ink := accent(k)
		frame(x,621,w-7,85,Color("334856") if lit or r.has_point(pointer) else PANEL,ink if lit or r.has_point(pointer) else BORDER)
		var centre := x+(w-7)*0.5
		machine(Vector2(centre,665),k,0,false,false,false,true)
		if w>=93: label(x+7,639,str(j+1),13,MUTED,mono)
		label(centre,682,C.PARTS[k][0],15,ink,heavy,true,w-13)
		label(centre,699,C.symbol(k,0),14,TEXT,mono,true,w-10)
	if level==0 and not future.won: guidance()
	elif tools.size()<=4:
		var x := 40+w*tools.size()
		label(x,645,"ASSEMBLY   /   "+str(plant.kind.size())+" machines",15,MINT,mono)
		label(x,672,"Drag machine to machine for a belt.",16,TEXT,regular)
		label(x,696,"Click to tune. Right-click removes.",16,MUTED,regular)

func inspector():
	frame(870,84,394,622,PANEL,BORDER)
	var job:Array = C.LEVELS[level]
	var game := C.strategic(level)
	var color := LILAC if game else HONEY
	var subhead := "STRATEGY LAB" if game else ("FREE BUILD" if level==C.FREE else "PRODUCTION ORDER")
	label(892,116,subhead,17,color,mono)
	btn("lab",1080,96,69,32,"Lab",MINT)
	if level!=C.FREE and not plant.won: btn("hint",1156,96,86,32,"Hint",HONEY)
	para(892,151,job[1],346,18,TEXT,3)
	if game: payoffs()
	else: manifest()
	box(891,429,351,2,BORDER)
	if plant.won:
		label(892,461,"DELIVERED",20,MINT,mono)
		para(892,489,job[5],346,16,TEXT,6)
		btn("next",892,636,348,49,"Open workshop   →" if level==17 else "Next contract   →",TEXT,true)
	elif hint:
		label(892,461,"FIELD NOTE",17,HONEY,mono)
		para(892,492,job[4],344,17,TEXT,7)
		btn("hint",892,646,348,39,"Back to inspector")
	else:
		readout()

func manifest():
	var goal:Array = C.LEVELS[level][2]
	if level==C.FREE:
		label(892,227,"OUTPUT BATCHES",15,MINT,mono)
		var y := 260
		for cell in plant.kind:
			if plant.kind[cell]!="ship": continue
			label(892,y,"Dock %d"%cell,16,HONEY)
			para(892,y+22,series(plant.recent[cell]),342,16,TEXT,2)
			y+=74
		return
	label(892,221,"NEEDED",15,MUTED,mono)
	label(1193,221,"%d / %d"%[plant.correct,goal.size()],15,MINT,mono,true)
	var cols := 3 if level in [9,10] else (6 if level in [6,7] else 5)
	var w := floorf(352.0/cols)
	for i in goal.size():
		var x := 891+(i%cols)*w
		var y := 231+floori(i/float(cols))*33
		var bad := i==plant.failed
		var c := MINT if i<plant.correct else (ROSE if bad else BORDER)
		frame(x,y,w-5,29,BLACK,c)
		label(x+(w-5)/2,y+21,C.fmt(goal[i]),17,TEXT if c==BORDER else c,mono,true,w-9)
	var y := 238+ceili(goal.size()/float(cols))*33
	var title := "DISPATCH   /   LIVE OUTPUT"
	var data := series(plant.shipped.slice(-6))
	var msg := "A fresh batch starts after every edit."
	var missing:bool = future.shipped.is_empty()
	if missing:
		data = "Dispatch needs a belt" if source_of(29)<0 else "No crates reach Dispatch"
		for cell in plant.kind:
			if not plant.outgoing[cell].is_empty() or future.recent[cell].is_empty() or plant.kind[cell] in F.DOCK: continue
			title = C.PARTS[plant.kind[cell]][0].to_upper()+"   /   NOT SHIPPED"
			data = series(plant.recent[cell].slice(-6))
			msg = "Drag a belt from this machine to send its output."
			break
		if level==0 and not guided_belt().is_empty() and guided_belt()[0]==20:
			msg = "The highlighted Scale needs input from Counter."
	label(892,y+14,title,15,MINT,mono)
	label(892,y+39,data if data!="" else "In transit",18,TEXT,mono,false,346)
	if plant.failed!=-1:
		msg = "Crate %d brought %s. Need %s."%[plant.failed+1,C.fmt(plant.shipped[plant.failed]),C.fmt(goal[plant.failed])]
	elif missing: pass
	elif level==10: msg = "Reference     pi ≈ 3.141593"
	elif level==9: msg = "Reference     phi ≈ 1.618034"
	elif level in [6,7]: msg = "Red flashes mark rejected numbers."
	elif level==8: msg = "Seed crates leave before the first input."
	label(892,415,msg,15,ROSE if plant.failed!=-1 else MUTED,regular,false,344)

func payoffs():
	var m := C.matrix(level)
	var names := C.choices(level)
	label(892,216,"A / B",14,MUTED,mono)
	for i in 2:
		label(1061+116*i,216,names[i],16,ROSE,heavy,true)
		label(891,248+i*34,names[i],16,MINT,heavy)
		for j in 2:
			var lit:bool = not plant.rounds.is_empty() and plant.rounds[-1][0]==i and plant.rounds[-1][1]==j
			var pay:Array = m[2*i+j]
			frame(1006+116*j,226+i*34,110,30,BLACK,HONEY if lit else BORDER)
			label(1038+116*j,247+i*34,str(pay[0]),18,MINT,mono,true)
			label(1061+116*j,247+i*34,"/",14,MUTED,mono,true)
			label(1084+116*j,247+i*34,str(pay[1]),18,ROSE,mono,true)
	label(892,315,"Your row pays green. Their column pays pink.",15,MUTED,regular,false,347)
	if level in C.MIXED:
		label(892,343,"EXPECTED PAYOFF FOR A",15,HONEY,mono)
		if plant.replies.is_empty():
			label(892,369,"Route a Mixer into Mill A.",16)
			return
		label(892,366,"vs Left   %+.3f     vs Right   %+.3f"%plant.replies,16,TEXT,mono)
		label(892,398,"Worst case     %.4f"%minf(plant.replies[0],plant.replies[1]),19,MINT,mono)
		return
	label(892,345,"A   %d"%plant.scores[0],20,MINT,mono)
	label(969,345,"B   %d"%plant.scores[1],20,ROSE,mono)
	label(1082,345,"ROUND %02d / %02d"%[plant.rounds.size(),plant.round_limit()],15,MUTED,mono)
	if plant.rounds.is_empty():
		para(892,374,"Connect Counter → Policy → mill. Click each policy to set its action.",344,16)
		return
	var last:Array = plant.rounds[-1]
	label(892,373,"Last    "+names[last[0]]+"  /  "+names[last[1]],16,TEXT)
	if level==17:
		var match_id := mini(3,(plant.rounds.size()-1)/6)
		label(892,405,"Rival     "+["Share","Take","Copy","Grudge"][match_id],17,HONEY)
	else: label(892,403,"Gain if A switches  %+d    B  %+d"%[last[4],last[5]],16,HONEY,mono)

func series(data:Array) -> String:
	var strings := PackedStringArray()
	for v in data: strings.append(C.fmt(v))
	return "   ".join(strings)

func readout():
	var cell := hover if hover in plant.kind else focus
	var k:String = plant.kind.get(cell,"")
	var hot := target(pointer)
	if hot.begins_with("part/") or armed!="":
		k = hot.substr(5) if hot.begins_with("part/") else armed
		cell = -1
	if k!="":
		var p:int = plant.param.get(cell,0)
		var heading:String = C.PARTS[k][0]
		var help:String = C.PARTS[k][1]
		var setting := C.symbol(k,p)
		if k=="scale" and cell>=0 and not plant.recent[cell].is_empty():
			help += "\nLast crate     %s × %s = %s"%[C.fmt(plant.memory[cell].input),C.fmt(C.PARTS[k][2][p]),C.fmt(plant.recent[cell][-1])]
		if k=="plan":
			var names := C.choices(level)
			setting = [names[0],names[1],"0 then 1","1 then 0","Copy","Grudge"][p]
			help = "0 = %s. 1 = %s. "%names+["Always send 0.","Always send 1.","Alternate from 0.","Alternate from 1.","Start at 0. Repeat their previous action.","Start at 0. After their first 1, keep sending 1."][p]
		if k=="mix" and cell!=-1:
			help += "  Inputs %d/2."%plant.incoming[cell].size()
		label(892,462,heading+"    "+setting,19,accent(k),heavy,false,228)
		if cell!=-1 and not cell in plant.fixed and C.PARTS[k][2].size()>1:
			btn("turn",1136,440,105,34,"Change",TEXT)
		para(892,495,help,348,16,TEXT,4)
		if cell!=-1:
			var state := status(cell)
			label(892,579,"LATEST   /   "+(state if state!="" else str(cell)),14,ROSE if state!="" else MUTED,mono)
			var stream := series(plant.recent[cell].slice(-5))
			label(892,603,stream if stream!="" else "No crates yet",16,TEXT,mono,false,346)
			var seq:Array = future.sample.get(cell,[])
			if not seq.is_empty():
				label(892,632,"BATCH START   /   PREVIEW",14,MINT,mono)
				label(892,657,series(seq),16,TEXT,mono,false,346)
			elif state!="":
				var guide:String = {"NO FEED":"Follow the idle belt back to a source.", "NO INPUT":"Drag a belt here from a source.", "NEED B":"Add a second belt from another machine.", "NO BELT":"Drag from here to a receiver."}[state]
				para(892,636,guide,345,16,HONEY,2)
		else:
			para(892,596,"Click an empty tile to install. Click a machine to tune it. Drag between them to lay a belt.",349,16,MUTED,4)
	else:
		label(892,464,"BUILD A LINE",17,HONEY,mono)
		para(892,496,"Pick a machine below, then click a pad. Drag from one machine to another to lay a belt.",347,17)
		para(892,577,"Click a machine to tune it. Drag another belt from its output to split the stream. Right-click a belt or machine to remove it.",347,16,MUTED,5)
	var msg := plant.error
	if msg=="" and not plant.busy and not plant.won:
		if C.strategic(level) and (not plant.rounds.is_empty() or not plant.replies.is_empty()): msg = "Try another policy or setting."
		elif level==0 and not guided_belt().is_empty(): msg = "Waiting for "+("Counter" if guided_belt()[0]==20 else "a belt to Dispatch")
		elif not plant.links.is_empty(): msg = "Batch ended. Edit or restart."
	if msg!="": label(892,686,msg,15,ROSE,heavy,false,346)
	elif paused: label(892,686,"PAUSED   /   Space resumes",15,HONEY,mono)
	else: label(892,686,"TICK %03d     /     %s"%[plant.tick,"RUNNING" if plant.busy else "READY"],14,MUTED,mono)

func contracts():
	draw_rect(Rect2(0,0,1280,720),Color("071220ec"))
	frame(82,40,1116,640,BASE,BORDER)
	label(118,91,"Contracts",30,TEXT)
	label(320,89,"%d of 18 delivered"%cleared.size(),18,MINT)
	btn("catalog",1030,61,132,42,"Back")
	for j in 18:
		var col := 0 if j<6 else (1 if j<11 else 2)
		var row:int = j-[0,6,11][col]
		var x := 118+col*351
		var y := 161+62*row
		if row==0: label(x,144,["I    PRODUCTION","II    NUMBER LAB","III    GAME THEORY"][col],17,HONEY,mono)
		var rect := Rect2(x,y,333,59)
		var on := available(j)
		if on: buttons["job/"+str(j)] = rect
		frame(x,y,333,59,Color("284454") if on and rect.has_point(pointer) else PANEL,HONEY if j==level else BORDER)
		label(x+13,y+36,"%02d"%(j+1),17,MINT if j in cleared else MUTED,mono)
		label(x+54,y+36,C.LEVELS[j][0] if on else "Locked",18,TEXT if on else STEEL)
		if j in cleared: label(x+285,y+36,"OK",15,MINT,mono)
	btn("job/18",118,609,274,45,"Open workshop",TEXT,true)
	label(420,637,"Use all number machines here. Each contract column also has its own starting point.",16,MUTED,regular)

func manual():
	draw_rect(Rect2(0,0,1280,720),Color("071220ed"))
	frame(157,61,966,590,BASE,BORDER)
	label(198,118,"Operator's handbook",29)
	btn("help",960,85,125,43,"Back")
	var entries := [
		["01   Build","Drag between machines to lay belts. A second belt from a source copies its stream. Drop a machine on a belt to insert it. Drag to a used single input to replace its belt."],
		["02   Tune","Click a machine to change its setting. Shift + click cycles backwards. For Combine, the first incoming belt is A in green. The second is B in violet."],
		["03   Inspect","Hover a machine to read its last five values and the first five from a fresh batch. Aim for every value in the manifest in order. Editing restarts all counters."],
		["04   Experiment","Right-click to remove a belt or machine. Z undoes an edit. Space pauses. Right arrow steps once. F changes speed. R restarts. H shows a hint."],
		["05   Trade","Mill A chooses a row, Mill B a column. Each box lists both rewards. Switch gains compare changing one move while holding the other fixed."],
		["06   Explore","L opens the lab. Tab opens contracts. The workshop uses 64 inputs per counter and up to 512 ticks per batch. M toggles sound. F11 toggles fullscreen."]
	]
	for j in entries.size():
		var y := 172+75*j
		label(199,y,entries[j][0],18,HONEY)
		para(386,y,entries[j][1],680,16,TEXT,3)
