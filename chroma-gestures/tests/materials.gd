extends SceneTree

const R = preload("res://materials/rooms.gd")
const B = preload("res://materials/bench.gd")
const PLAYS = preload("res://tests/bench.gd").PLAYS
var g
var failures := 0

func _initialize():
	call_deferred("run")

func check(ok:bool,what:String):
	if not ok:
		failures += 1
		print("FAIL ",g.level+1," ",what)

func snap(tag:String):
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/mat"+tag+".png")

func mouse(pos:Vector2,pressed:bool):
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = pos
	g._input(e)

func run():
	g = preload("res://materials/workshop.tscn").instantiate()
	g.testing = true
	root.add_child(g)
	g.activate("map")
	g.activate("visit23")
	check(g.book and g.level==0,"chapter lock")
	await snap("locked")
	g.activate("map")
	for i in R.DATA.size():
		if g.level!=i:
			check(false,"advance")
			g.complete = i
			g.open_room(i)
		for j in 9: g._process(0.06)
		await snap(str(i+1))
		check(g.parts==R.start(i) and not g.finished,"untouched start")
		for action in PLAYS[i]:
			var id:int = action[0]
			var from:Vector2 = g.center(g.parts[id].at)+Vector2(3,-2)
			var to:Vector2 = from+Vector2(1,2) if action.size()==1 else g.center(Vector2i(action[1],action[2]))+Vector2(-1,4)
			var original:Array = g.parts.duplicate(true)
			mouse(from,true)
			check(g.chosen==id,"hit test "+str(action))
			var slide := InputEventMouseMotion.new()
			slide.position = to
			g._input(slide)
			check(g.parts==original,"preview is reversible")
			if action.size()>1:
				check(g.preview and not g.preview.why,"legal preview")
				if i in [3,6,9,13,16,18]: await snap("drag"+str(i+1))
			mouse(to,false)
			check(g.parts!=original,"committed "+str(action))
			var changed:Array = g.parts.duplicate(true)
			g._process(0.12)
			await process_frame
			g.undo()
			check(g.parts==original,"undo restores materials")
			mouse(from,true)
			mouse(to,false)
			check(g.parts==changed,"repeating a move is consistent")
			g._process(0.35)
		check(g.finished and g.complete==i+1,"solved through gestures")
		if i in [0,13,20,23]: await snap("win"+str(i+1))
		g.activate("next")
	await snap("all")
	g.open_room(2)
	var initial:Array = g.parts.duplicate(true)
	var left:Vector2 = g.center(g.parts[0].at)
	var right:Vector2 = g.center(g.parts[1].at)
	mouse(left,true)
	mouse(right,false)
	check(g.parts==initial and not g.saved,"collision preserves state")
	print("Mouse playthrough of 24 material rooms, failures = ",failures)
	quit(failures)
