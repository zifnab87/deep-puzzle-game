extends SceneTree

const Fixtures = preload("res://tests/plans.gd")
const C = preload("res://contracts.gd")
var g
var failures := 0
var render := false

func _initialize():
	call_deferred("test")

func check(ok:bool,what:String):
	if not ok:
		failures += 1
		print("FAIL ",g.level+1," ",what)

func draw_ui():
	g.queue_redraw()
	await process_frame
	await process_frame

func snap(name:String):
	if not render: return
	await draw_ui()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+name+".png")

func mouse(p:Vector2,down:bool,right:=false):
	var e := InputEventMouseButton.new()
	e.position = p
	e.pressed = down
	e.button_index = MOUSE_BUTTON_RIGHT if right else MOUSE_BUTTON_LEFT
	g._input(e)

func click(p:Vector2,right:=false):
	mouse(p,true,right)
	mouse(p,false,right)

func press(id:String):
	if render:
		if not g.buttons.has(id):
			check(false,"missing button "+id)
			g.command(id)
		else: click(g.buttons[id].get_center())
	else: g.command(id)

func test():
	render = DisplayServer.get_name()!="headless"
	g = preload("res://foundry.tscn").instantiate()
	g.testing = true
	root.add_child(g)
	g.set_process(false)
	g._process(0.06)
	await snap("intro")
	# Regression from the first contract. A disconnected x3 occupies the
	# x2 input. Both direct rewiring and the guide must fix it in one step.
	var disconnected := [[[24,"scale",0],[33,"scale",1]],[[24,29],[33,24]]]
	g.plant.restore(disconnected)
	g.updated()
	g._process(.34)
	check(g.status(33)=="NO INPUT" and g.status(24)=="NO FEED","unpowered chain")
	check(g.guided_belt()==[20,24] and g.plant.shipped.is_empty(),"guide target")
	await snap("unfed")
	press("guide")
	check(g.future.won and g.source_of(24)==20,"guide recovery")
	g.command("undo")
	check(g.plant.blueprint()==disconnected,"undo rewiring")
	mouse(g.point(20),true)
	mouse(g.point(24),false)
	g._process(4.5)
	check(g.plant.won and g.plant.shipped==[2.0,4.0,6.0,8.0,10.0,12.0,14.0,16.0],"replacement by drag")
	g.command("clear")
	mouse(g.point(20),true)
	mouse(g.point(29),false)
	g._process(2.0)
	check(g.plant.shipped[0]==1 and g.plant.failed==0,"bypass")
	g.armed = "scale"
	click(g.point(24))
	check(g.future.won and g.plant.links.size()==2,"insert into live belt")
	g.command("clear")
	click(g.point(24))
	mouse(g.point(20),true)
	mouse(g.point(24),false)
	g._process(1.7)
	check(g.status(24)=="NO BELT" and g.plant.recent[24].slice(0,3)==[2.0,4.0,6.0] and g.plant.shipped.is_empty(),"visible intermediate numbers")
	g.pointer = Vector2.ZERO
	g._process(0.01)
	await snap("partial")
	press("guide")
	check(g.future.won,"guide output")
	g.command("clear")
	g.cleared.clear()
	g._process(0.01)
	check(g.available(6) and g.available(11) and not g.available(3) and g.available(C.FREE),"locking")
	for i in C.FREE:
		if g.level!=i:
			check(false,"level did not advance")
			g.cleared.append(i-1)
			g.open_level(i)
		if render: await draw_ui()
		var recipe:Array = Fixtures.BLUEPRINTS[i]
		for part in recipe[0]:
			press("part/"+part[1])
			if not render: g.held_tool = false
			click(g.point(part[0]))
			check(g.plant.kind.has(part[0]),"place "+part[1])
			for j in part[2]: click(g.point(part[0]))
			if i==0:
				click(g.point(part[0]),true)
				check(not g.plant.kind.has(part[0]),"remove")
				g.command("undo")
				check(g.plant.kind.has(part[0]),"undo")
		for pair in recipe[1]:
			mouse(g.point(pair[0]),true)
			mouse(g.point(pair[1]),false)
		check(g.future.won,"live projection")
		g.pointer = Vector2.ZERO
		g._process(0.01)
		g.command("pause")
		g._process(0.4)
		check(g.plant.tick==0,"pause")
		g.command("step")
		check(g.plant.tick==1,"step")
		g.command("pause")
		var stop := int(g.future.tick*0.68)
		for j in 290:
			g._process(0.098)
			if g.plant.won or g.plant.tick>=stop: break
		g._process(0.035)
		if i in [0,2,5,6,8,9,10,11,13,16,17]: await snap("live"+str(i+1))
		for j in 520:
			g._process(0.12)
			if not g.plant.busy: break
		check(g.plant.won and i in g.cleared,"delivered")
		if render: await draw_ui()
		if i in [0,4,8,10,11,14,16,17]: await snap("won"+str(i+1))
		press("lab")
		var snapshot:Array = g.plant.blueprint()
		if i in [1,6,9,10,11,15,16]:
			if i==6:
				g.command("sieve2")
				g.command("sieve3")
			if i==10: g.command("pi1000")
			if i==16: g.command("third")
			await snap("lab"+str(i+1))
		check(g.lab and snapshot==g.plant.blueprint(),"independent lab")
		g.command("lab")
		if render: await draw_ui()
		press("next")
		await process_frame
	check(g.level==C.FREE,"workshop")
	await snap("free")
	g.command("help")
	await snap("manual")
	g.command("help")
	g.command("catalog")
	await snap("contracts")
	press("job/8")
	check(g.future.won and g.plant.links.size()==5,"saved layout")
	g.audio.silence()
	await create_timer(0.36).timeout
	print("Sumworks mouse test | 18 contracts | failures = ",failures)
	quit(1 if failures>0 else 0)
