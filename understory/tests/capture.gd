extends SceneTree
## Optional recording of the opening puzzle and the hidden rose solution.
## Run with a graphical Godot build. The MJPEG is written to the project cache.
const FPS = 24
func _initialize():
	call_deferred("capture")

func capture():
	if DisplayServer.get_name()=="headless":
		printerr("Capture needs a window. Use probe.gd and controls.gd for headless tests.")
		quit(1)
		return
	var out = FileAccess.open("res://.godot/preview.mjpg",FileAccess.WRITE)
	if not out:
		quit(1)
		return
	var view = preload("res://atlas.tscn").instantiate()
	view.testing = true
	root.add_child(view)
	view.set_process(false)
	await process_frame
	for i in 2:
		if i: view.secret()
		else: view.watch()
		var end = 0
		while end<FPS*2:
			view._process(1.0/FPS)
			if not view.demo: end += 1
			await RenderingServer.frame_post_draw
			out.store_buffer(root.get_texture().get_image().save_jpg_to_buffer(0.94))
	out.close()
	quit()
