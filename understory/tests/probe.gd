extends SceneTree

var view
var errors := 0
var rendered := false

func _initialize():
	call_deferred("start")

func check(condition: bool, msg: String):
	if not condition:
		print("FAIL ",msg)
		errors += 1

func snap(title: String):
	await process_frame
	if rendered:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/"+title+".png")

func press_viewer_button(button: Control):
	# Send input through Godot's own viewport for the graphical run. This
	# catches decoration or overlapping labels accidentally eating clicks.
	if not rendered:
		button.pressed.emit()
		return
	var point := button.get_global_rect().get_center()
	var hover := InputEventMouseMotion.new()
	hover.position = point
	root.push_input(hover,true)
	for pressed in [true,false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = point
		click.pressed = pressed
		root.push_input(click,true)

func start():
	rendered = DisplayServer.get_name()!="headless"
	view = preload("res://atlas.tscn").instantiate()
	view.testing = true
	root.add_child(view)
	view.playing = false
	var skip: int = 0
	var limit: int = view.entries.size()
	var args := OS.get_cmdline_user_args()
	if args.size()>=2:
		skip = args[0].to_int()
		limit = mini(limit,args[1].to_int())
	if args.has("full"):
		check(limit==20,"20 independent families")
	var total := 0
	var returns := Image.create(1500,(limit-skip)*160,false,Image.FORMAT_RGBA8)
	var mistakes := Image.create(1800,(limit-skip)*160,false,Image.FORMAT_RGBA8)
	var sheet := Image.create(1800,(limit-skip)*160,false,Image.FORMAT_RGBA8)
	for family in range(skip,limit):
		view.current = family
		var idea: Dictionary = view.entries[family]
		check(idea.rooms.size()==6,idea.name)
		var visited := {}
		for move in idea.rooms[5].moves:
			visited[int(move.from)] = true
		check(visited.size()==5,idea.name+" uses all five discoveries")
		view.book.open_reader(family,0)
		var design: Label = view.book.get_node("%Design")
		check(design.get_visible_line_count()>=design.get_line_count(),"design wrap "+idea.name)
		view.close_book()
		for j in 6:
			view.present(j)
			view.playing = false
			var room: Dictionary = idea.rooms[j]
			var label: Label = view.get_node("%Timeline").get_child(j).get_node("%BeatTitle")
			var title_width := label.get_theme_font("font").get_string_size(label.text,0,-1,label.get_theme_font_size("font_size")).x
			check(title_width<=label.size.x,"room card "+room.name)
			check(room.moves.size()==(5 if j==5 else 3) and room.at>=1 and room.at<=room.moves.size(),room.name)
			for k in room.moves.size():
				view.jump_to_input(k)
				check(view.input_index==k,"input seek "+room.name)
				if j==5:
					check(view.get_node("%Ability").text==idea.rooms[view.source].insight,"lesson text "+room.name)
					check(view.source>=0 and view.source<5,"source "+room.name)
			view.playing = false
			for progress in [0.07,0.15,0.239,0.304,0.4,0.55,0.711,0.823,0.879,0.925,0.987]:
				view.scrub(progress)
				var stage = view.theatre.play
				check(stage.room==j and stage.bad==(progress<view.REWIND_END),room.name+" status")
				for node in ["Beat","Explanation","Ability","AbilityLabel","Principle","Goal","Input","Folio"]:
					var lab: Label = view.get_node("%"+node)
					var font: Font = lab.get_theme_font("font")
					var sz := lab.get_theme_font_size("font_size")
					if lab.autowrap_mode!=TextServer.AUTOWRAP_OFF:
						if lab.get_visible_line_count()<lab.get_line_count():
							check(false,"line count "+node+" "+lab.text)
					elif font.get_string_size(lab.text,0,-1,sz).x>lab.size.x+1:
						check(false,"width "+node+" "+lab.text)
				if rendered:
					await RenderingServer.frame_post_draw
					if args.has("samples") and (progress in [0.304,0.879] or (j==5 and progress in [0.55,0.711,0.823,0.925,0.987])):
						var shot: Image = view.theatre.get_viewport().get_texture().get_image()
						shot.convert(Image.FORMAT_RGBA8)
						var row := (family-skip)*160
						var region := Rect2i(0,0,300,160)
						if progress==0.879:
							sheet.blit_rect(shot,region,Vector2i(j*300,row))
						elif progress==0.304:
							mistakes.blit_rect(shot,region,Vector2i(j*300,row))
						else:
							var col := [0.55,0.711,0.823,0.925,0.987].find(progress)
							returns.blit_rect(shot,region,Vector2i(col*300,row))
				else:
					await process_frame
				total += 1
			view.scrub(0.09)
			check(view.theatre.play.bad,room.name+" backward seek")
		print("REEL ",family+1,"  ",idea.name)
	if rendered and args.has("samples"):
		sheet.save_png("res://.godot/reels%d.png" % skip)
		returns.save_png("res://.godot/last%d.png" % skip)
		mistakes.save_png("res://.godot/mistakes%d.png" % skip)
	if skip==0:
		view.current = 0
		view.pick(5)
		await process_frame
		press_viewer_button(view.get_node("%Inputs").get_child(2))
		check(view.input_index==2,"input button")
		view.playing = false
		view.transport()
		view.scrub(0.721)
		await snap("return")
		var here: float = view.time
		var lesson: int = view.source
		press_viewer_button(view.get_node("%GoToSource"))
		check(view.step==lesson,"linked room")
		await snap("linked")
		press_viewer_button(view.get_node("%Back"))
		check(view.step==5 and is_equal_approx(view.time,here),"back from source")
		view.current = 0
		view.present(0)
		view.playing = false
		view.scrub(0.252)
		view.transport()
		await snap("mistake")
		view.scrub(0.881)
		await snap("landing")
		press_viewer_button(view.get_node("%Read"))
		await snap("reader")
		check(view.book.visible,"reader opens")
		view.book.get_node("%Notebook").text = "a specimen note"
		view.book.edit()
		check(view.notes.get(0)=="a specimen note","note captured")
		press_viewer_button(view.book.get_node("%Close"))
		check(not view.book.visible,"reader dismisses")
		view.favorite()
		view.browse(true)
		await snap("saved")
		check(view.book.filtered==[0],"saved filter")
		view.book.reset()
		await snap("index")
		for group in range(1,6):
			view.book.get_node("%ThemeFilter").select(group)
			view.book.filter_changed()
			check(view.book.filtered.size()>0,"filter "+str(group))
		view.book.reset()
		view.book.turn_page(1)
		await snap("index2")
		view.book.get_node("%Search").text = "specimen note"
		view.book.filter_changed()
		check(view.book.filtered==[0],"search notes")
		view.book.get_node("%Search").text = "16"
		view.book.filter_changed()
		check(view.book.filtered==[15],"find by number")
		view.close_book()
		await process_frame
		press_viewer_button(view.get_node("%Audio"))
		check(view.sound and view.score.enabled,"sound enabled")
		view.score.effect("interval",0,false,0.0,0.9)
		if rendered:
			check(view.score.voices.size()>=2,"procedural voices")
		press_viewer_button(view.get_node("%Audio"))
		check(not view.score.enabled,"sound disabled")
		press_viewer_button(view.get_node("%Solution"))
		check(not view.theatre.play.bad,"jump to solution")
		press_viewer_button(view.get_node("%Mistake"))
		check(view.theatre.play.bad,"jump to mistake")
		view._process(0.1)
		press_viewer_button(view.get_node("%Previous"))
		check(view.current==view.entries.size()-1,"previous wrap")
		press_viewer_button(view.get_node("%Next"))
		check(view.current==0,"next wrap")
		view.continuous = true
		view.scrub(0.999)
		view._process(0.1)
		check(view.step==1 and view.time==0,"advance to next room")
		view.continuous = false
		view.pick(5)
		view.scrub(0.999)
		view._process(0.1)
		check(view.step==5 and not view.playing,"stop")
	# Allow the audio server to release the now stopped dummy voices.
	if rendered:
		await create_timer(0.25).timeout
	print("Checked ",total," poses, ",errors," failed checks.")
	quit(1 if errors else 0)
