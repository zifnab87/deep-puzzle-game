extends SceneTree
## Use a private storage path for every menu operation, including New Game.
const State = preload("res://catalogue.gd")
var failures := 0
var h

func _initialize():
	call_deferred("test")

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		print("FAIL ",label)

func snap(name: String):
	if DisplayServer.get_name()=="headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+name+".png")

func test():
	h = preload("res://archive.tscn").instantiate()
	h.testing = true
	for layer in ["LowerRoom","UpperRoom","UpperStacks","LowerStacks","LowerCabinets","UpperCabinets","Overlay"]:
		h.get_node("%"+layer).hide()
	root.add_child(h)
	check(h.get_node("%LowerRoom").is_visible_in_tree() and h.get_node("%UpperStacks").visible,"reset isolated layers")
	check(h.get_node("%LowerCabinets").visible and h.get_node("%Overlay").visible,"restore UI and cabinets")
	current_scene = h
	h.set_process(false)
	h.game.storage = "res://.godot/menu-test.cfg"
	h.menu.session_requested.disconnect(h.change_visit)
	h.open_menu(true)
	check(h.menu.visible and not h.hud.visible, "opening menu")
	await snap("welcome")
	h.menu.toggle_graphics()
	check(root.msaa_3d == Viewport.MSAA_DISABLED and not h.hall.skylight.shadow_enabled,"light graphics")
	h.menu.toggle_graphics()
	check(root.msaa_3d == Viewport.MSAA_4X and h.hall.skylight.shadow_enabled,"quality graphics")
	h.menu.choose(3)
	check(h.mode=="help" and h.hud.visible,"controls")
	h.action("back")
	check(h.menu.visible,"return to menu")
	h.menu.choose(0)
	check(h.mode=="" and h.hud.visible, "resume")
	h.player.begin_look(Vector2(50,50))
	h.player.turn(Vector2(110,-30))
	h.player.end_look()
	h.action("zoom_in")
	h._process(0.5)
	check(h.cam.fov<60.0 and h.player.yaw<0, "drag and zoom")
	var zoomed: float = h.cam.fov
	h.inspect(36)
	check(h.cam.fov==63, "inspection is independent of zoom")
	h.set_mode("")
	check(is_equal_approx(h.cam.fov,zoomed),"restore zoom after inspection")
	h.pull(13)
	h.game.stamp(13,"fibo")
	h.pull(7)
	h.open_menu()
	h.menu.choose(1)
	h.menu.choose(0)
	if h.menu.page=="overwrite":
		h.menu.choose(1)
	var path: String = h.menu.slot_path(0)
	var slot := State.new(false,path)
	check(slot.restored and slot.earned==1 and slot.active==7 and is_equal_approx(slot.zoom,1.1),"save snapshot")
	h.menu.choose(1)
	h.menu.choose(0)
	check(h.menu.page=="overwrite","confirm before overwrite")
	h.menu.back()
	h.menu.back()
	h.menu.choose(4)
	check(h.menu.page=="new", "confirm before clearing")
	var next := []
	h.menu.session_requested.connect(func(state): next.append(state))
	h.menu.choose(1)
	check(next.size()==1 and next[0].earned==0 and next[0].bag.is_empty(),"fresh game")
	h.menu.game = next[0]
	h.menu.home()
	h.menu.choose(2)
	await snap("loadMenu")
	h.menu.choose(0)
	check(h.menu.page=="restore","confirm before loading")
	h.menu.choose(1)
	check(next.size()==2 and next[1].active==7 and next[1].marks.fibo==[13],"restore selected slot")
	var previous := State.new(false,h.menu.slot_path(3))
	check(previous.earned==0 and previous.restored, "previous visit preserved")
	check(State.new(false,path).active==7,"manual slot unchanged")
	# Continue through the same scene reload used in the actual game.
	h.change_visit(next[1])
	await scene_changed
	h = current_scene
	check(h.game.earned == 1 and h.game.active == 7 and h.mode == "", "resume into scene")
	check(13 in h.library.cases.fibo.cards and h.game.testing, "restored art and isolated save")
	check(h.stacks.loose.get(7,0) == h.game.families[7].size()-1, "restored floor")
	h.audio.silence()
	h.queue_free()
	await process_frame
	print("Visit tests complete. Failures: ",failures)
	quit(1 if failures else 0)
