extends SceneTree
## Optional silent preview. Write an MJPEG stream to the editor cache so
## the capture doesn't require installing any encoder or modifying a save.

const FPS := 24

func _initialize():
	call_deferred("record")

func record():
	var file := FileAccess.open("res://.godot/preview.mjpg",FileAccess.WRITE)
	if not file:
		quit(1)
		return
	var view = preload("res://atlas.tscn").instantiate()
	view.testing = true
	root.add_child(view)
	view.set_process(false)
	await process_frame
	for room in [0,5]:
		view.present(room)
		var frames := roundi(view.seconds*FPS)
		for frame in frames+FPS:
			view.scrub(minf(1,frame/float(frames)))
			if frame==frames:
				view.playing = false
				view.transport()
			await RenderingServer.frame_post_draw
			var picture := root.get_texture().get_image()
			file.store_buffer(picture.save_jpg_to_buffer(0.94))
	file.close()
	print("Captured the first visit and return at ",FPS," fps.")
	quit()
