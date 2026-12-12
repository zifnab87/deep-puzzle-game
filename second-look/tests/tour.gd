extends SceneTree
const Rules = preload("res://exhibits.gd")
const PATHS = {
	2:[0,5,1,4,2,3,7], 4:[0,2,0,0,2,2], 8:[1,2,2,0],
	9:[0,0,0,0,1,1], 10:[0,0,1,3,4], 11:[0,0,1,0],
	12:[1,0,0,1,0,1,0,1,0,0], 13:[0,0,1,1,2], 14:[0,2,0,2,1],
	15:[2,2,0,1], 16:[1,0,1,2], 17:[0,0,0,0,0,0],
	18:[1,2,0,3], 19:[1,2,0,0], 20:[0,0,1,0,2,3,4],
	21:[0,0,0,1,2], 22:[3,1,0], 23:[2,0,1,1,1,1], 24:[0,0,1,2],
	25:[0,1,3], 26:[1,0,0,0,0,0,1,1], 27:[0,0,1,2]
}
var g
var failures := 0
var render := false

func _initialize():
	call_deferred("tour")

func check(ok:bool,what:String):
	if not ok:
		failures += 1
		print("FAIL room ",g.game.index+1," ",what," / ",g.game.state)

func capture(suffix:String):
	if not render: return
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png("res://.godot/room%d%s.png"%[g.game.index+1,suffix])

func wait_for_motion(seconds:=0.75):
	for i in ceili(seconds*30):
		g._process(1.0/30)

func at(id:int) -> Vector2:
	for t in g.props.targets:
		if t[0]==id: return g.pos_of(t)
	return Vector2(-1,-1)

func mouse(p:Vector2,pressed:bool):
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = p
	g._input(e)

func touch(id:int,delta:=Vector2.ZERO):
	var point := at(id)
	check(g.pick(point)==id,"pointer at %d got %d"%[id,g.pick(point)])
	mouse(point,true)
	if delta!=Vector2.ZERO:
		var e := InputEventMouseMotion.new()
		e.position = point+delta
		g._input(e)
		wait_for_motion(0.25)
	mouse(point+delta,false)
	g.pointer = Vector2.ZERO
	wait_for_motion()

func tour():
	render = DisplayServer.get_name()!="headless"
	g = preload("res://gallery.tscn").instantiate()
	g.testing = true
	root.add_child(g)
	g.set_process(false)
	g.action("room4")
	check(g.game.index==0,"locked")
	for i in Rules.COUNT:
		await process_frame
		wait_for_motion(1.2)
		if g.game.index!=i:
			check(false,"enter room %d"%i)
			g.open_room(i)
			wait_for_motion(1.2)
		check(not g.game.solved,"fresh")
		await capture("")
		g.zoom = -0.72
		wait_for_motion(0.1)
		if i in [3,4,5,7]: await capture("zoom")
		g.zoom = 1.2
		wait_for_motion(0.1)
		if i in [0,1,6]: await capture("wide")
		g.zoom = 0.0
		wait_for_motion(0.1)
		match i:
			0:
				touch(0,Vector2(-158,0))
				touch(5)
				check(g.game.history.size()==2 and g.game.state.count(0)==5,"retrieve stock")
				for id in [1,4,0,3]: touch(id)
			1:
				touch(1)
				touch(0,Vector2(0,36))
			3:
				touch(0,Vector2(0,-95))
				touch(1,Vector2(0,95))
			5:
				touch(0)
				check(g.game.state.count(1)==0,"phantom")
				touch(11)
				touch(21)
			6:
				touch(0)
				touch(2)
				check(not g.game.solved,"reject only matches")
				touch(3)
				touch(0)
			7:
				touch(5)
				check(not g.game.solved,"different shade")
				touch(21)
			_:
				for step in PATHS[i].size():
					touch(PATHS[i][step])
					if step==0 and i in [2,4,8,11,15,16,19,23,26,27]: await capture("mid")
					if step==1 and i in [4,12,14,15,20,27]: await capture("late")
					if step==5 and i==2: await capture("buy")
		check(g.game.solved and g.cleared==i+1,"solve")
		wait_for_motion(1.0)
		await capture("done")
		g.action("compare")
		wait_for_motion()
		check(g.game.solved,"compare preserves solve")
		if i in [2,3,4,7]: await capture("compare")
		g.props.compare = false
		wait_for_motion()
		if render:
			await process_frame
			mouse(Vector2(1020,650),true)
			mouse(Vector2(1020,650),false)
		else: g.action("next")
		wait_for_motion(1.6)
	check(g.book and g.credits,"exit to journal")
	await capture("book")
	check(g.notes.size()==Rules.COUNT,"journal records")
	g.action("notes2")
	check(g.book and g.review==2 and "Linen" in g.notes[2],"bed receipt")
	await capture("notes")
	g.action("book")
	check(g.book and g.review==-1,"close receipt")
	for i in Rules.COUNT:
		await process_frame
		g.action("room%d"%i)
		check(g.game.index==i and not g.game.solved,"revisit")
	g.open_room(7)
	g.act(5)
	g.action("undo")
	check(g.game.state==[-1],"undo")
	g.action("reset")
	check(g.game.history.is_empty(),"reset")
	# The accelerated run queues 28 rooms of notes in under a second.
	g.music.silence()
	await create_timer(0.35).timeout
	print("Second Look | 28 rooms | failures = ",failures)
	quit(1 if failures>0 else 0)
