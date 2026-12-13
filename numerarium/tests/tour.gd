extends SceneTree
var h
var display := false
var failures := 0

func _initialize():
	call_deferred("test")

func check(ok:bool,s:String):
	if not ok:
		failures += 1
		print("FAIL ",s)

func tick(n:int):
	for j in n: h._process(0.01667)

func snap(name:String):
	if not display: return
	h.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+name+".png")

func point(n:int) -> Vector2:
	return h.cam.unproject_position(h.stacks.ground[n].tile.global_position)

func bay(k:String) -> Vector2:
	return h.cam.unproject_position(h.library.cases[k].to_global(Vector3(0,3.55+h.library.cases[k].top.position.y,0.67)))

func click(p:Vector2):
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.pressed = down
		e.position = p
		e.button_index = MOUSE_BUTTON_LEFT
		h._input(e)

func key(k:Key):
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = k
	h._input(e)

func press(id:String):
	if display:
		h.hud.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		check(h.hud.hits.has(id),"button "+id)
		if h.hud.hits.has(id): click(h.hud.hits[id].get_center())
	else: h.action(id)

func test():
	display = DisplayServer.get_name()!="headless"
	h = preload("res://archive.tscn").instantiate()
	h.testing = true
	root.add_child(h)
	h.set_process(false)
	h.pointer = Vector2.ZERO
	tick(2)
	await snap("hall")
	if display:
		var start := Time.get_ticks_msec()
		for j in 90:
			h._process(0.01667)
			await process_frame
		print("Opening view FPS ",roundi(90000.0/(Time.get_ticks_msec()-start)))
		click(bay("tri"))
		check(h.mode=="rules" and h.hud.study==1,"read by clicking a cabinet")
		key(KEY_ESCAPE)
	check(h.game.earned==0 and h.stacks.loose.size()==1906 and h.library.cases.size()==24,"initial state")
	for n in [3,4,5,7,8]:
		if not n in h.stacks.ground:
			check(false,"nearby "+str(n))
			continue
		h.stacks.aim(point(n))
		print("Near ",n," at ",point(n)," aimed ",h.stacks.target_n)
		check(h.stacks.target_n==n,"hover "+str(n))
	click(point(7))
	tick(60)
	click(point(4))
	tick(100)
	check(h.game.number(h.game.active)==4 and h.game.bag.size()==2,"picked two")
	await snap("bag")
	print("Test click at ",bay("prime")," hand ",h.game.bag)
	click(bay("prime"))
	tick(152)
	check(h.game.earned==0 and h.game.mistakes==1 and h.game.bag==[7,4],"wrong active leaves prime alone")
	await snap("wrong")
	h.file_at("sq")
	tick(125)
	check(h.game.earned==1 and h.game.bag==[7] and 4 in h.game.marks.sq and h.game.active==0,"one copy")
	await snap("filed")
	key(KEY_R)
	await snap("guide")
	await press("study/2")
	await press("next")
	await press("example")
	tick(28)
	await snap("beads")
	key(KEY_ESCAPE)
	await press("shine")
	check(h.game.light=="family" and h.game.pinned=="sq" and 4 not in h.game.lit,"family lamp")
	key(KEY_TAB)
	await snap("atlas")
	await press("map/1")
	await snap("atlas2")
	await press("walk/special")
	tick(280)
	check(h.game.floor_id==1 and h.player.route.is_empty(),"cross-floor walk")
	await snap("up")
	key(KEY_F)
	tick(55)
	await snap("stacks")
	key(KEY_C)
	h.hud.focus_n = 1901
	await snap("album")
	await press("locate")
	tick(250)
	check(1901 in h.stacks.ground,"find pi")
	await snap("pi")
	if 1901 in h.stacks.ground: click(point(1901))
	tick(50)
	check(h.game.number(h.game.active)==1901,"take pi")
	h.file_at("special")
	tick(220)
	check(h.game.count("special")==1 and h.game.earned==2,"constant filed")
	key(KEY_L)
	await snap("lamp")
	key(KEY_ESCAPE)
	key(KEY_P)
	await snap("gifts")
	key(KEY_ESCAPE)
	key(KEY_T)
	tick(74)
	check(h.game.floor_id==0 and h.game.bag==[7],"return by lift")
	key(KEY_1)
	h.file_at("prime")
	key(KEY_1)
	tick(80)
	check(h.game.count("prime")==0,"selection cancels pending walk")
	key(KEY_E)
	tick(230)
	check(h.game.count("prime")==0 and h.game.active==7,"pinned rejection")
	h.file_at("prime")
	tick(180)
	check(h.game.count("prime")==1,"prime filed")
	h.inspect(1900)
	tick(8)
	await snap("large")
	tick(50)
	await snap("arranged")
	key(KEY_ESCAPE)
	for k in h.game.rules:
		h.walk_shelf(k,0)
		for j in 55:
			h._process(0.1)
			if not h.lift_time and h.player.route.is_empty(): break
		h.stacks.aim(bay(k))
		check(h.stacks.target_key==k and h.game.floor_id==h.game.rules.find(k)/12,"walk to "+k)
		await process_frame
	key(KEY_T)
	tick(65)
	h.walk_to(Vector3.ZERO,0,-0.36,"Centre")
	for j in 33: h._process(0.1)
	h.pin("sq",true)
	h.pointer = Vector2.ZERO
	tick(8)
	await snap("glow")
	for n in range(160,301):
		for k in h.game.missing(n):
			h.game.take(n)
			h.game.stamp(h.game.active,k)
		h.stacks.restack(n)
	check(h.game.earned>150,"unlock test powers")
	h.collect(8,true)
	check(h.game.bag.size()==4 and 8 not in h.stacks.loose,"stack lift takes a bounded pile")
	while not h.game.bag.is_empty():
		h.choose(h.game.bag.back())
		h.action("return")
	check(h.stacks.loose[8]==4,"restore stack")
	h.pull(11)
	var before:int = h.game.earned
	h.pull(9)
	check(9 not in h.game.lit,"family reserves held value")
	key(KEY_E)
	check(h.game.earned==before+1 and h.game.bag==[11] and 9 not in h.game.lit,"express post only handles selected copy")
	h.choose(11)
	key(KEY_E)
	check(h.game.earned==before+1 and h.game.bag==[11],"express post does not auto-correct")
	h.action("return")
	h.magnet()
	check(h.game.bag.size()==1 and h.game.number(h.game.active) in h.game.rows.sq,"lodestone picks one glowing value")
	h.action("return")
	h.walk_tile(16,false)
	for j in 20: h._process(0.1)
	h.pointer = point(16)
	h.stacks.aim(h.pointer)
	check(h.stacks.target_n==16,"foreground piles do not block 16")
	await snap("target16")
	var event := InputEventMouseButton.new()
	event.position = h.pointer
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.ctrl_pressed = true
	h._input(event)
	check(16 in h.game.marks.sq and h.game.earned==before+2,"quick post selects top copy")
	for n in h.game.stock:
		for k in h.game.missing(n):
			if n==1906: continue
			h.game.take(n)
			h.game.stamp(h.game.active,k)
		h.stacks.restack(n)
	h.pin("special",true)
	key(KEY_G)
	check(h.game.number(h.game.active)==1906 and h.game.earned==2999,"compass retrieves one last constant")
	key(KEY_E)
	tick(96)
	check(h.mode=="end" and h.game.earned==3000 and h.stacks.loose.is_empty(),"victory")
	await snap("complete")
	h.audio.silence()
	print("Hall tour complete. Failures: ",failures)
	h.queue_free()
	await process_frame
	quit(1 if failures else 0)
