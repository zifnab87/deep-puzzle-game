extends SceneTree
var g
var failed := 0
var render := false

func _initialize():
	call_deferred("tour")

func key(code:Key):
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = code
	g._input(e)

func check(ok:bool,what:String):
	if not ok:
		failed += 1
		print("FAIL ",what)

func frame(count:int,axis:=0.0):
	for j in count:
		g.h.step(1.0/120.0,axis,g.queued_jump)
		g.queued_jump = false
		g.events()
		g._process(1.0/120.0)

func snap(name:String):
	if not render: return
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+name+".png")

func tour():
	render = DisplayServer.get_name()!="headless"
	g = preload("res://grove.tscn").instantiate()
	g.testing = true
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	frame(123)
	await snap("first")
	key(KEY_H)
	await snap("firsthint")
	key(KEY_H)
	frame(22,1)
	key(KEY_SPACE)
	frame(79,1)
	frame(38)
	check(g.h.tile==14 and g.h.bits==1,"first jump and moth")
	await snap("caught")
	key(KEY_E)
	frame(33)
	await snap("uncoil")
	frame(130)
	check(g.h.line,"first unfold")
	await snap("open")
	frame(163,-1)
	frame(13)
	check(g.h.tile==11,"walk to arch")
	await snap("arch")
	key(KEY_W)
	frame(205)
	check(g.room.id==1 and 0 in g.beaten,"door and advance")
	key(KEY_ESCAPE)
	await snap("rooms")
	key(KEY_ESCAPE)
	key(KEY_TAB)
	g.pointer = g.mappos(13,Vector2(148,151),380)
	check(g.hovered_id()==13,"inspect moth on map")
	g.pointer = Vector2(118+1044*13.5/16.0,606)
	check(g.hovered_id()==13,"inspect moth on thread")
	await snap("map")
	g.pointer = Vector2(-1,-1)
	key(KEY_TAB)
	for id in range(1,13):
		g.begin(id)
		frame(105)
		if id in [1,3,4,5,6,9,10,11,12]: await snap("garden"+str(id+1))
		key(KEY_H)
		g.advice()
		check(g.hint_text!="","advice")
		if id==6:
			key(KEY_UP)
			frame(90)
			check(g.h.angle==1,"dial")
			await snap("turned")
			key(KEY_Z)
			check(g.h.angle==0,"undo")
			key(KEY_SPACE)
			frame(47)
			check(g.player_pos().y>=130,"top jump framing")
			await snap("leap")
			frame(90)
		if id==11:
			key(KEY_TAB)
			await snap("bigmap")
			key(KEY_TAB)
		key(KEY_E)
		frame(120)
		if id in [3,5,10,11]: await snap("line"+str(id+1))
		key(KEY_R)
		check(not g.h.line and g.h.tile==g.room.nest,"restart")
	g.petals = [0,1,2,3,4,5]
	check(not g.unlocked(12),"bonus locked")
	g.beaten = range(12)
	check(g.unlocked(12),"bonus gate")
	g.overlay = "ending"
	await snap("end")
	key(KEY_ENTER)
	await snap("all")
	g.sound.silence()
	g.queue_free()
	await create_timer(0.45).timeout
	print("Unspooled input and screen checks | failures = ",failed)
	quit(1 if failed>0 else 0)
