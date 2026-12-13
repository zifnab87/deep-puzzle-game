extends Node3D
## Coordinates the collection, the player and the menus. The scene owns
## the two floors. Each gallery, cabinet and stack owns its own artwork.
const State = preload("res://catalogue.gd")
const Book = preload("res://numbers.gd")
const Navigation = preload("res://player/navigation.gd")
const Library = preload("res://shelving.gd")
const Stacks = preload("res://furniture.gd")
const Delivery = preload("res://effects/delivery.gd")
const UI = preload("res://interface.gd")
const EDGE := Navigation.EDGE
const DECK := Stacks.DECK
const JADE := Color("54edc7")
const ACCENT := Delivery.ACCENT

@onready var floors := [%GreatHall, %Observatory]
@onready var player: Navigation = %Player
@onready var cam: Camera3D = player.camera
@onready var lens = player.table
@onready var hall = %Hall
@onready var library: Library = %CollectionManager
@onready var stacks: Stacks = %StackManager
@onready var deliveries: Delivery = %Deliveries
@onready var hud: UI = %Overlay
@onready var menu = %Menu
@onready var audio = %Sound

var game: State
var testing := false
var clock := 0.0
var pointer := Vector2(720,405)
var right_begin := Vector2.ZERO
var right_armed := false
var inspect_origin := ""
var rotating := false
var mode := ""
var from_menu := false
var closing := false
var finish := -1.0
var award := ""
var award_text := ""
var award_time := 0.0
var alert := ""
var alert_time := 0.0
var alert_bad := false
var gift_queue := []
var shower := 0.0
var streak := 0
var tip := ""
var lift_time := 0.0
var destination := 0
var route_after_lift := {}
var magnet_delay := 0.0

func _ready():
	%EditorLayers.prepare_for_play()
	if get_tree().has_meta("numerarium_visit") and not testing:
		game = get_tree().get_meta("numerarium_visit")
		get_tree().remove_meta("numerarium_visit")
	else:
		game = State.new(testing)
		if not testing:
			open_menu.call_deferred(true)
	get_window().title = "Numerarium   •   Growing Galleries"
	audio.muted = game.muted
	player.setup(game, testing)
	hall.setup(game,cam,[%LowerRoom,%UpperRoom])
	hud.setup(self)
	library.setup(game,floors)
	stacks.setup(game,cam,library)
	deliveries.setup(game,cam,library,stacks)
	menu.setup(game)
	menu.graphics_changed.connect(apply_graphics)
	apply_graphics()
	menu.resumed.connect(resume)
	menu.controls_requested.connect(show_controls)
	menu.session_requested.connect(change_visit)
	menu.quit_requested.connect(quit_game)
	show_floor()
	stacks.animate_tiles(0,0)
	if not testing:
		get_tree().auto_accept_quit = false
		pointer = get_viewport().get_mouse_position()
	audio.note(3,0,-22)
	audio.note(6,0.09,-20)

func apply_graphics():
	var view := get_viewport()
	var light := game.light_graphics
	view.msaa_3d = Viewport.MSAA_DISABLED if light else Viewport.MSAA_4X
	view.scaling_3d_scale = 0.80 if light else 1.0
	hall.skylight.shadow_enabled = not light

func show_floor():
	for f in floors.size():
		floors[f].visible = f == game.floor_id
	hall.show_floor()
	stacks.show_floor()

func _notification(what: int):
	if not is_node_ready() or testing:
		return
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		right_armed = false
		player.end_look(false)
		rotating = false

func quit_game():
	if closing:
		return
	game.save()
	if game.save_result != OK and not game.read_error and not menu.visible:
		open_menu()
		menu.home("Save failed. Try a manual save before quitting.")
		return
	closing = true
	player.end_look(false)
	audio.muted = true
	set_process(false)
	await get_tree().create_timer(0.18).timeout
	get_tree().quit()

func change_visit(next: State):
	get_tree().set_meta("numerarium_visit",next)
	audio.silence()
	get_tree().reload_current_scene.call_deferred()

func open_menu(first := false):
	stop_walk()
	player.end_look()
	right_armed = false
	stacks.clear_target()
	mode = "menu"
	hud.hide()
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	if not first:
		game.save()
	menu.open(first)

func resume():
	menu.hide()
	hud.show()
	hud.hits.clear()
	mode = ""
	pointer = get_viewport().get_mouse_position()
	hud.queue_redraw()

func show_controls():
	resume()
	from_menu = true
	set_mode("help")

func inspect(n:int):
	if n<1: return
	if n>Book.LIMIT:
		if mode!="rules": set_mode("rules")
		hud.study = 23
		hud.page = n-Book.LIMIT-1
		return
	inspect_origin = mode if mode in ["album","rules","shelf"] else ""
	set_mode("lens")
	lens.inspect(n)
	audio.note(5,0,-18)
	audio.note(9,0.12,-20)

func set_mode(id:String):
	right_armed = false
	if mode=="lens":
		lens.leave()
		rotating = false
		if id=="": id = inspect_origin
		inspect_origin = ""
	player.end_look()
	if id == "" and from_menu:
		from_menu = false
		open_menu()
		return
	stop_walk()
	hud.hits.clear()
	mode = "" if mode==id else id
	if mode=="album" and game.active>0: hud.focus_n = game.number(game.active)
	if mode=="map": hud.map_floor = game.floor_id
	hud.entry = ""
	hud.queue_redraw()

func feedback(s:String,bad:=false,t:=2.25):
	alert = s
	alert_time = t
	alert_bad = bad
	if bad: audio.note(1,0,-19)

func celebrate(a:String,b:String):
	gift_queue.append([a,b])
	shower = 1.45

func choose(n:int):
	stop_walk()
	if game.select(n):
		tip = ""
		alert_time = 0
		audio.note(8,0,-22)

func put_back(copy_id:int):
	if copy_id not in game.bag: return
	if game.active==copy_id:
		stop_walk()
		tip = ""
	deliveries.cancel_inflight(copy_id)
	var n := game.release(copy_id)
	stacks.restack(n)
	stacks.animate_tiles(0,clock)
	audio.note(2,0,-21)
	feedback("%s returned to its stack."%Book.face(n))
	hud.hits.clear()
	hud.queue_redraw()

func action(id:String):
	hud.queue_redraw()
	if id.begins_with("rack/"):
		var k := id.substr(5)
		if k in library.cases:
			hud.viewed = k
			set_mode("shelf")
		return
	if id.begins_with("read/"):
		inspect(int(id.substr(5)))
		return
	if id.begins_with("study/"):
		hud.study = int(id.substr(6))
		hud.page = 0
		return
	if id.begins_with("drop/"):
		put_back(int(id.substr(5)))
		return
	if id.begins_with("pick/"):
		choose(int(id.substr(5)))
		return
	if id.begins_with("tile/"):
		hud.focus_n = int(id.substr(5))
		return
	if id.begins_with("pin/"):
		pin(id.substr(4),false)
		return
	if id.begins_with("walk/"):
		var k := id.substr(5)
		set_mode("")
		walk_shelf(k,0)
		return
	if id.begins_with("lamp/"):
		if game.earned<1: return
		game.light = id.substr(5)
		game.operand = clampi(int(hud.entry) if hud.entry!="" else game.operand,1,Book.LIMIT)
		game.rebuild_light()
		stacks.repaint_piles()
		set_mode("")
		return
	if id.begins_with("map/"):
		hud.map_floor = int(id.substr(4))
		return
	if id.begins_with("go/"):
		var v := int(id.substr(3))
		set_mode("")
		walk_tile(v,false)
		return
	if id.begins_with("wall/"):
		walk_wall(int(id.substr(5)))
		return
	match id:
		"pause": open_menu()
		"zoom_in": player.adjust_zoom(1)
		"zoom_out": player.adjust_zoom(-1)
		"zoom_reset": player.adjust_zoom(0)
		"groups","square","triangle","cube":
			lens.arrange(id)
			audio.note(6,0,-18)
		"narrow","wider":
			lens.spread(1 if id=="wider" else -1)
			audio.note(8,0,-21)
		"help","album","map","gifts","rules","lamp": set_mode(id)
		"lift": lift(1-game.floor_id)
		"earlier","later":
			var offset := 1 if id=="later" else -1
			hud.viewed = game.rules[posmod(game.rules.find(hud.viewed)+offset,game.rules.size())]
		"about":
			hud.study = game.rules.find(hud.viewed)
			hud.page = 0
			set_mode("rules")
		"face":
			var angle := atan2(player.observer.x,player.observer.z)
			if Vector2(player.observer.x,player.observer.z).length()<4: angle = player.yaw
			walk_to(player.observer,angle,-0.6,"Looking toward the stacks")
		"shine": pin(game.rules[hud.study],true)
		"send":
			if game.active==0: feedback("Choose one copy from your bag.")
			elif game.pinned=="": set_mode("map")
			else:
				stop_walk()
				if game.earned>=24: resolve(game.active,game.pinned,true)
				else: file_at(game.pinned)
		"guide":
			if game.active>0:
				var k:String = game.missing(game.number(game.active))[0]
				walk_shelf(k,0)
		"pageback","pageforward":
			var count := ceili(game.stock.size()/100.0)
			var p := posmod((hud.focus_n-1)/100+(1 if id=="pageforward" else -1),count)
			hud.focus_n = p*100+1
			hud.entry = ""
		"clear":
			game.light = ""
			game.pinned = ""
			game.rebuild_light()
			stacks.repaint_piles()
			set_mode("")
		"back": set_mode("")
		"choose_family": set_mode("rules")
		"inspect": inspect(hud.focus_n if mode=="album" else game.number(game.active))
		"example": inspect(hud.example())
		"prev","next":
			var row:Array = game.rows[game.rules[hud.study]]
			hud.page = posmod(hud.page+(1 if id=="next" else -1),row.size())
		"quiet":
			game.muted = not game.muted
			audio.muted = game.muted
			game.save()
			audio.note(7)
		"slow","fast":
			game.sensitivity = clampf(game.sensitivity+(-0.15 if id=="slow" else 0.15),0.25,2.5)
			game.save()
		"locate":
			var n := hud.focus_n
			set_mode("")
			if n in stacks.loose: walk_tile(n,false)
			else:
				for copy_id in game.bag:
					if game.number(copy_id)==n:
						choose(copy_id)
						break
		"hint":
			if game.active==0: feedback("Choose one number first.")
			else:
				var k:String = game.missing(game.number(game.active))[0]
				tip = "" if tip!="" else "Floor %d   ·   %s   ·   %s    /    %s"%[1+game.rules.find(k)/12,Book.WALLS[(game.rules.find(k)%12)/3],Book.HEAD[k][0],Book.explain(k,game.number(game.active))]
		"return": put_back(game.active)
		"nearest","draw":
			if id=="draw" and game.earned<250:
				feedback("Star compass unlocks at 250 copies.")
				return
			if game.earned<5:
				feedback("Compass unlocks at 5 copies.")
				return
			var closest := INF
			var near := 0
			for n in stacks.loose:
				if not game.shown(n): continue
				var d := distance_to_point(stacks.homes[n])+(60 if (n-1)/960!=game.floor_id else 0)
				if d<closest:
					closest = d
					near = n
			if not near: feedback("No loose matches. Change the lantern or check your bag.")
			elif id=="draw" and game.earned>=250:
				if game.full(): feedback("Bag full. File a copy to make space.")
				else:
					stop_walk()
					pull(near)
			else: walk_tile(near,false)

func pin(k:String,shine:bool):
	game.pinned = k
	if shine and game.earned: game.light = "family"
	game.rebuild_light()
	stacks.repaint_piles()
	set_mode("")
	feedback(("Lighting up " if game.light=="family" else "Pinned ")+Book.HEAD[k][0])

func lift(f:int):
	player.focused_case = ""
	if f==game.floor_id or lift_time>0: return
	stacks.target_n = 0
	stacks.target_key = ""
	destination = f
	lift_time = 1.0
	audio.note(3,0,-18)
	audio.note(7,0.12,-17)
	audio.note(10,0.28,-17)
	stop_walk()

func ride(dt:float):
	lift_time = maxf(0,lift_time-dt)
	if lift_time<=0.5 and game.floor_id!=destination:
		game.floor_id = destination
		player.observer.y = 3.8+DECK*destination
		cam.position = player.observer
		game.location = player.observer
		game.save()
		show_floor()
	cam.position.y = player.observer.y+(-1 if destination==0 else 1)*(1-lift_time if lift_time>0.5 else -lift_time)*4.0
	if lift_time==0:
		player.route = route_after_lift
		route_after_lift = {}

func pull(n:int):
	if n not in stacks.loose: return
	if not game.take(n):
		feedback("Hand full. File a copy or return one to the floor.")
		return
	tip = ""
	alert_time = 0
	deliveries.draw_in(n)
	audio.gather(n,game.bag.size())

func collect(n:int,stack:bool):
	pull(n)
	if stack and game.earned>=8:
		while n in stacks.ground and not game.full(): pull(n)

func magnet():
	if game.full() or not player.route.is_empty() or game.earned<16: return
	var near := 0
	var distance := 9.3 if game.earned>=60 else 4.65
	for n in stacks.ground:
		if not game.shown(n): continue
		var d := distance_to_point(stacks.homes[n])
		if d<distance:
			distance = d
			near = n
	if near:
		pull(near)
		magnet_delay = 0.27

func reach_for(n:int,stack:=false):
	stop_walk()
	if game.full():
		feedback("Hand full. File a copy or return one to the floor.")
	elif reachable(n): collect(n,stack)
	else:
		walk_tile(n,true)
		player.route.stack = stack

func file_at(k:String):
	stop_walk()
	if game.active==0:
		if game.bag.is_empty():
			hud.study = game.rules.find(k)
			hud.page = 0
			set_mode("rules")
		else: feedback("Choose one copy from your bag.")
		return
	if not k in game.floor_rules() or distance_to_point(library.cases[k].global_position)>game.throw_range():
		walk_shelf(k,game.active)
		return
	resolve(game.active,k)

func resolve(copy_id:int,k:String,post:=false):
	if copy_id==0 or copy_id!=game.active: return
	if post:
		if k!=game.pinned or game.earned<24: return
	elif not k in game.floor_rules() or distance_to_point(library.cases[k].global_position)>game.throw_range(): return
	var n := game.number(copy_id)
	var origin := deliveries.hand_spot(copy_id)
	var result := game.stamp(copy_id,k)
	var name_text:String = Book.HEAD[k][0]
	match result:
		"repeat": feedback("%s is already shelved in %s."%[Book.face(n),name_text])
		"wrong":
			streak = 0
			feedback("%s misses %s    /    %s"%[Book.face(n),name_text,Book.explain(k,n)],true,3.8)
		"ok":
			if deliveries.inflight.has(copy_id): origin = deliveries.cancel_inflight(copy_id)
			var slot := library.register_value(k,n)
			hud.viewed = k
			if post:
				library.cases[k].show_value(n)
				deliveries.flash(cam.position-cam.basis.z*1.85+cam.basis.y*0.26,JADE)
			else: deliveries.deliver(n,k,origin,slot)
			stacks.far_model(n)
			streak += 1
			tip = ""
			var status := "All copies filed" if game.missing(n).is_empty() else game.tally(n)+" copies filed"
			feedback("%s    /    %s    /    %s"%[name_text,Book.explain(k,n),status],false,2.75)
			audio.send(1,mini(streak,4))
			if n in Book.TALES and game.missing(n).is_empty(): celebrate("Inside "+str(n),Book.story(n))
			var i := game.rules.find(k)
			if game.complete(i):
				celebrate(name_text+" restored","%d of 24 cabinets filled."%game.completed())
				audio.chime(false)
				var spot:Vector3 = library.cases[k].to_global(Vector3(0,library.cases[k].height()-0.25,1.05))
				deliveries.phases.append([0.6,spot,ACCENT[i%4]])
				hall.owl.flutter(spot+Vector3.UP*0.8)
				hall.repaint()
			for gift in State.GIFTS:
				if game.earned==gift[0]: celebrate(gift[1],gift[2])
			if game.done(): finish = 1.5

func stop_walk():
	player.stop()
	stacks.highlight = 0

func walk_to(p: Vector3, angle: float, tilt: float, title: String, tile:=0, key:="", held:=0):
	stacks.highlight = 0
	player.start(p,angle,tilt,title,tile,key,held)
	alert_time = 0

func walk_wall(i:int):
	var angle := -i*PI/2
	walk_to(Vector3(0,player.observer.y,-15.0).rotated(Vector3.UP,angle),angle,-0.16,Book.WALLS[i]+" wall")

func walk_shelf(k:String,held:int):
	var g:Node3D = library.cases[k]
	var text:String = Book.HEAD[k][0]
	if held: text = "File %s in %s"%[Book.face(game.number(held)),text]
	walk_to(g.global_position+g.global_basis.z*7.1,g.global_rotation.y,clampf((library.cases[k].height()*0.6-3.8)*0.1,-0.16,0.11),text,0,k,held)
	connect_floors(game.rules.find(k)/12)

func walk_tile(n:int,take:bool):
	var home:Vector3 = stacks.homes[n]
	var v := player.observer-home
	v.y = 0
	if v.length_squared()<0.1: v = -Vector3(home.x,0,home.z)
	var p := home+v.normalized()*2.2
	if maxf(absf(p.x),absf(p.z))>EDGE: p = home-Vector3(home.x,0,home.z).normalized()*2.2
	var a := atan2(p.x-home.x,p.z-home.z)
	walk_to(p,a,-0.955,("Collect %s" if take else "Find %s")%Book.face(n),n if take else 0)
	connect_floors((n-1)/960)
	stacks.highlight = n
	if not take: hall.owl.flutter(home+Vector3.UP*2.15)

func connect_floors(f:int):
	if game.floor_id==f: return
	route_after_lift = player.route.duplicate()
	route_after_lift.end.y = 3.8+DECK*f
	route_after_lift.start.y = route_after_lift.end.y
	lift(f)

func ground_click(p:Vector2):
	var ray := cam.project_ray_normal(p)
	if ray.y>=-0.05: return
	var dest := cam.position-ray*(cam.position.y-game.floor_id*DECK)/ray.y
	walk_to(dest,player.yaw,player.pitch,"Walking")

func wall_number() -> int:
	return posmod(roundi(-player.yaw/(PI/2)),4)


func distance_to_point(p:Vector3) -> float:
	var delta := p-cam.position
	return Vector2(delta.x,delta.z).length()

func reachable(n:int) -> bool:
	return distance_to_point(stacks.homes[n])<=game.reach()


func move(dt: float):
	var reached := player.move(dt, library)
	stacks.stream_near()
	if reached.is_empty():
		if player.route.is_empty():
			stacks.highlight = 0
		return
	if reached.tile > 0:
		collect(reached.tile,reached.get("stack",false))
	elif reached.held > 0:
		resolve(reached.held,reached.key)
	elif stacks.highlight in stacks.ground:
		feedback("Found %s    /    Click to collect" % Book.face(stacks.highlight))
	stacks.highlight = 0

func _process(dt:float):
	clock += dt
	hall.tick(dt)
	if menu.visible:
		return
	if lens.visible: lens.tick(dt)
	var hovered:String = hud.target(pointer)
	if lift_time>0:
		ride(dt)
	elif mode=="":
		move(dt)
		magnet_delay = maxf(0,magnet_delay-dt)
		if not testing and Input.is_key_pressed(KEY_SPACE) and magnet_delay<=0: magnet()
		if hovered=="" and not player.looking and not hud.blocks(pointer): stacks.aim(pointer)
		else:
			stacks.target_key = ""
			stacks.target_n = 0
		award_time = maxf(0,award_time-dt)
		if award_time==0 and not gift_queue.is_empty():
			var gift:Array = gift_queue.pop_front()
			award = gift[0]
			award_text = gift[1]
			award_time = 3.7
			audio.note(6,0,-18)
			audio.note(8,0.07,-18)
			audio.note(11,0.16,-18)
	else:
		stacks.target_key = ""
		stacks.target_n = 0
	stacks.animate_tiles(dt,clock)
	library.tick(dt,stacks.target_key,audio)
	deliveries.tick(dt)
	if finish>0:
		finish -= dt
		if finish<=0:
			shower = 2.4
			audio.chime(true)
			set_mode("end")
			for k in game.rules:
				deliveries.flash(library.cases[k].to_global(Vector3(0,3.8,1)),ACCENT[game.rules.find(k)%4],true)
	shower = maxf(0,shower-dt)
	alert_time = maxf(0,alert_time-dt)
	var hand := hovered!="" or (mode=="" and (stacks.target_n>0 or stacks.target_key!=""))
	Input.set_default_cursor_shape(Input.CURSOR_DRAG if player.looking else (Input.CURSOR_POINTING_HAND if hand else Input.CURSOR_ARROW))
	audio.accompany(dt,game.earned/float(game.required),wall_number())
	hud.queue_redraw()

func cycle(by:int):
	if game.bag.is_empty(): return
	var index := game.bag.find(game.active)
	if index<0: index = -1 if by>0 else 0
	choose(game.bag[posmod(index+by,game.bag.size())])

func _input(e:InputEvent):
	if not game or lift_time>0 or closing: return
	if menu.visible:
		if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE:
			menu.back()
			get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseMotion:
		pointer = e.position
		if mode=="lens" and rotating:
			lens.spin += e.relative.x*0.012
			lens.incline = clampf(lens.incline+e.relative.y*0.012,-1.42,1.42)
		player.turn(e.relative)
		return
	if e is InputEventMouseButton:
		pointer = e.position
		if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			if mode=="lens": action("wider" if e.button_index==MOUSE_BUTTON_WHEEL_UP else "narrow")
			elif mode=="":
				var step := 1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -1
				if e.ctrl_pressed or game.bag.is_empty():
					player.adjust_zoom(step)
				else:
					cycle(-step)
			return
		if mode=="lens":
			if e.button_index==MOUSE_BUTTON_LEFT: rotating = e.pressed and hud.target(pointer)==""
			if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:
				set_mode("")
				return
		elif e.button_index==MOUSE_BUTTON_RIGHT:
			if e.pressed and mode=="rules":
				set_mode("")
				return
			if e.pressed:
				right_armed = true
				var hit := hud.target(pointer)
				var hand_slot := hit.begins_with("pick/") or hit.begins_with("drop/")
				if not hand_slot: stop_walk()
				right_begin = pointer
				player.drag_length = 0.0
				if mode=="" and not hand_slot:
					player.begin_look(pointer)
			else:
				if not right_armed: return
				right_armed = false
				player.end_look()
				pointer = right_begin
				if player.drag_length<6:
					var item:String = hud.target(right_begin)
					if mode=="" and (item.begins_with("pick/") or item.begins_with("drop/")):
						inspect(game.number(int(item.substr(5))))
					elif (item.begins_with("tile/") and mode=="album") or (item.begins_with("read/") and mode=="shelf"):
						inspect(game.number(int(item.substr(5))))
					elif mode=="" and item=="":
						stacks.aim(right_begin)
						if stacks.target_n>0: inspect(stacks.target_n)
						elif stacks.target_value>0: inspect(stacks.target_value)
						elif stacks.target_key!="":
							hud.study = game.rules.find(stacks.target_key)
							hud.page = 0
							set_mode("rules")
			return
		if e.button_index!=MOUSE_BUTTON_LEFT or not e.pressed: return
		var id:String = hud.target(pointer)
		if id!="":
			action(id)
			return
		if mode!="" or hud.blocks(pointer): return
		stacks.aim(pointer)
		if stacks.target_n>0 and e.ctrl_pressed and game.earned>=150 and game.pinned!="":
			stop_walk()
			if game.full(): feedback("Bag full. File a copy first.")
			else:
				pull(stacks.target_n)
				action("send")
		elif stacks.target_n>0: reach_for(stacks.target_n,e.shift_pressed)
		elif stacks.target_key!="": file_at(stacks.target_key)
		else: ground_click(pointer)
		return
	if not e is InputEventKey or not e.pressed or e.echo: return
	if mode=="lens":
		match e.keycode:
			KEY_I,KEY_ESCAPE,KEY_ENTER,KEY_SPACE: set_mode("")
			KEY_1: action("groups")
			KEY_2: action("square")
			KEY_3: action("triangle")
			KEY_4: action("cube")
			KEY_LEFT: action("narrow")
			KEY_RIGHT: action("wider")
		return
	if mode in ["lamp","album"]:
		if e.keycode>=KEY_0 and e.keycode<=KEY_9:
			hud.entry = (hud.entry+str(e.keycode-KEY_0)).right(4)
		elif e.keycode==KEY_BACKSPACE: hud.entry = hud.entry.left(-1)
		if mode=="album" and hud.entry!="":
			hud.focus_n = clampi(int(hud.entry),1,game.stock.size())
	if e.keycode==KEY_I:
		if mode=="album": inspect(hud.focus_n)
		elif mode=="":
			if stacks.target_n>0: inspect(stacks.target_n)
			elif game.active: inspect(game.number(game.active))
			else: feedback("Hover over a number to inspect its beads.")
		return
	match e.keycode:
		KEY_ESCAPE:
			if not player.route.is_empty(): stop_walk()
			elif mode=="": open_menu()
			else: set_mode("")
		KEY_TAB,KEY_V: set_mode("map")
		KEY_B: action("rack/"+(stacks.target_key if stacks.target_key!="" else hud.viewed))
		KEY_L: set_mode("lamp")
		KEY_P: set_mode("gifts")
		KEY_R: set_mode("rules")
		KEY_C: set_mode("album")
		KEY_M: action("quiet")
		KEY_F11:
			var full := DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		_:
			if mode!="": return
			if e.keycode>=KEY_1 and e.keycode<=KEY_8:
				var slot:int = e.keycode-KEY_1
				if slot<game.bag.size(): choose(game.bag[slot])
				return
			match e.keycode:
				KEY_EQUAL,KEY_PLUS,KEY_KP_ADD: player.adjust_zoom(1)
				KEY_MINUS,KEY_KP_SUBTRACT: player.adjust_zoom(-1)
				KEY_0: player.adjust_zoom(0)
				KEY_SPACE:
					if game.earned<16: feedback("Lodestone unlocks at 16 copies.")
				KEY_G: action("draw")
				KEY_T: action("lift")
				KEY_Q: action("nearest")
				KEY_H: action("hint")
				KEY_F: action("face")
				KEY_Z: walk_wall(posmod(wall_number()-1,4))
				KEY_X: walk_wall(posmod(wall_number()+1,4))
				KEY_E:
					if game.pinned!="": action("send")
					elif stacks.target_n>0: reach_for(stacks.target_n,e.shift_pressed)
					elif stacks.target_key!="": file_at(stacks.target_key)
				KEY_BACKSPACE: action("return")
