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

func click(p:Vector2,button:=MOUSE_BUTTON_LEFT):
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.pressed = down
		e.position = p
		e.button_index = button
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
	await snap("empty")
	var p := point(4)
	click(p,MOUSE_BUTTON_RIGHT)
	check(h.mode=="lens" and h.lens.number==4,"right-click opens")
	click(p,MOUSE_BUTTON_RIGHT)
	check(h.mode=="","second right-click closes and stays closed")
	h.pull(12)
	h.pull(36)
	tick(45)
	await snap("remove")
	if display:
		var hand:Vector2 = h.hud.hits["pick/36"].get_center()
		click(hand,MOUSE_BUTTON_RIGHT)
		tick(52)
		check(h.mode=="lens" and h.lens.number==36,"inspect carried 36")
		await snap("factors36")
		click(hand,MOUSE_BUTTON_RIGHT)
		check(h.mode=="","hand right-click closes")
	await press("drop/12")
	check(h.game.bag==[36] and h.game.active==36 and h.stacks.loose[12]==h.game.families[12].size(),"return only unselected copy")
	h.action("return")
	h.walk_shelf("prime",0)
	for i in 28: h._process(0.08)
	h.pointer = Vector2.ZERO
	var r = h.library.cases.prime
	var high:int = h.game.rows.prime.back()
	h.pull(high)
	tick(30)
	h.file_at("prime")
	check(r.rows.size()==r.lines and h.game.count("prime")==1,"largest expands fully with only one filed")
	var old := 0.0
	for j in 145:
		tick(1)
		check(r.extent>=old and r.extent-old<1.0,"one line at a time")
		old = r.extent
		if j==42: await snap("rising")
		if j==82: await snap("rising2")
	check(r.extent == r.rows.size() and r.extent==r.lines and r.cards.has(high),"expanded and delivered")
	await snap("primeHigh")
	for n in [2,3,7,5]:
		h.pull(n)
		h.file_at("prime")
	tick(47)
	check(r.cards.size()==5 and r.highest==289 and r.extent==r.lines and r.extent == r.rows.size(),"lower numbers fill gaps without shrinking")
	for i in range(4,290):
		var n:int = r.order[i]
		if n in h.game.marks.prime: continue
		h.game.take(n)
		h.game.stamp(h.game.active,"prime")
		h.library.register_value("prime",n)
		h.library.cases["prime"].show_value(n)
		h.stacks.restack(n)
	tick(14)
	check(r.cards.size()==290,"all 290 permanent places")
	for i in 290:
		var n:int = r.order[i]
		check(n in r.cards and r.cards[n].global_position.is_equal_approx(h.library.cases["prime"].destination(i)),"stable position "+str(n))
	await snap("allPrimes")
	key(KEY_B)
	await snap("readPrimes")
	check(h.mode=="shelf" and h.hud.viewed=="prime","open full cabinet")
	if display:
		await press("read/7")
		check(h.mode=="lens" and h.lens.number==7,"inspect shelved value")
		click(Vector2(545,420),MOUSE_BUTTON_RIGHT)
		check(h.mode=="shelf","close to cabinet")
	key(KEY_ESCAPE)
	# Out-of-order saves from the original revolving display.
	for n in [1,13,5]:
		h.game.take(n)
		h.game.stamp(h.game.active,"fibo")
		h.library.register_value("fibo",n)
		h.library.cases["fibo"].show_value(n)
		h.stacks.restack(n)
	h.walk_shelf("fibo",0)
	for j in 52: h._process(0.1)
	var fib = h.library.cases.fibo
	check(h.game.marks.fibo==[1,5,13] and fib.cards.size()==3,"out-of-order Fibonacci entries")
	for pair in [[1,0],[13,5],[5,3]]:
		check(fib.cards[pair[0]].global_position.is_equal_approx(h.library.cases["fibo"].destination(pair[1])),"reserved fibonacci slot")
	check(fib.highest==5 and fib.extent==2 and 8 not in fib.cards,"reserved gaps remain empty")
	await snap("fibonacci")
	h.action("rack/fibo")
	await snap("fibview")
	h.set_mode("")
	for k in h.game.rules:
		var n:int = h.library.cases[k].order.back()
		if n not in h.game.marks[k]:
			h.game.take(n)
			h.game.stamp(h.game.active,k)
			h.library.register_value(k,n)
			h.library.cases[k].show_value(n)
		check(h.library.cases[k].rows.size()==h.library.cases[k].lines,"highest expands "+k)
		check(h.library.cases[k].SILL+h.library.cases[k].lines*h.library.cases[k].pitch+1.95<8.2,"ceiling "+k)
	for i in 30: h._process(0.1)
	h.walk_shelf("semi",0)
	for i in 35: h._process(0.1)
	await snap("largest")
	h.audio.silence()
	print("Cabinet tests complete. Failures: ",failures)
	h.queue_free()
	await process_frame
	quit(1 if failures else 0)
