extends SceneTree

const L = preload("res://lessons.gd")
const Op = preload("res://operation.gd")
var g
var failures := 0

func _initialize():
	call_deferred("run")

func check(ok:bool,what:String):
	if not ok:
		failures += 1
		print("FAIL ",g.index+1," ",what)

func snap(tag:String):
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/"+tag+".png")

func trace_hint():
	var line:PackedVector2Array = g.hint_line.duplicate()
	check(line.size()>1,"hint available")
	if line.size()<2: return
	for j in line.size()+1:
		var e
		if j==0 or j==line.size():
			e = InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = j==0
		else: e = InputEventMouseMotion.new()
		e.position = line[mini(j,line.size()-1)]+Vector2(2.2*sin(j*0.4)+1,cos(j*0.5)*2.1-1)
		g._input(e)

func run():
	g = preload("res://main.tscn").instantiate()
	g.testing = true
	root.add_child(g)
	g.activate("rooms")
	g.activate("visit15")
	check(g.index==0 and g.map_open,"room lock")
	await snap("locked")
	g.activate("rooms")
	for i in L.ROOMS.size():
		if g.index!=i:
			check(false,"failed to advance")
			g.unlocked = i
			g.open_room(i)
		check(g.rack==L.start(i) and not g.solved and not g.moves,"fresh entrance")
		check(not g.target.is_empty() and g.target!=g.rack,"meaningful target")
		if g.room[5]==0: check(not g.hint_line.is_empty(),"automatic hint")
		g.hint_at = g.clock-1.6
		await snap("lesson"+str(i+1))
		for j in g.example.size():
			var s:Dictionary = g.example[j]
			check(g.legal(s),"intended move is available")
			var before:Array = g.rack
			var expected := Op.apply(before,s)
			check(expected!=before,"move has effect")
			g.activate("hint")
			trace_hint()
			if s.area.has_area():
				check(g.focus and g.focus.area==s.area,"area selection")
				g.hint_at = g.clock-1.6
				await snap("loop"+str(i+1))
				trace_hint()
			if g.rack!=expected:
				check(false,"gesture "+str(s)+" got "+str(g.rack)+" expected "+str(expected)+" "+g.message)
				break
			if i==0:
				g.undo()
				check(not g.moves and g.rack==before and not g.solved,"undo")
				g.activate("hint")
				trace_hint()
			g._process(0.20)
			await snap("move%d-%d"%[i+1,j+1])
			g._process(0.35)
		check(g.solved,"auto win")
		check(g.unlocked==i+1,"unlock next")
		if i==0 or i==15: await snap("win"+str(i))
		g.activate("next")
	await snap("all")
	print("16 gesture rooms, failures = ",failures)
	quit(failures)
