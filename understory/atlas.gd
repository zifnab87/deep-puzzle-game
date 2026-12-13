@tool
extends Control
## A deterministic reel for each room. Its timeline contains a mistake,
## a reverse pass over the same poses, then every correct input.
const Catalogue = preload("res://fieldbook/catalogue.gd")
const Pixel = preload("res://art/pixel.gd")
const PREFS := "user://understory_mechanics.cfg"
const SPEEDS := [1.0,1.5,2.0,0.65]
const FAIL_END := 0.365
const REWIND_END := 0.438
const MARKS := [0.0,0.31,0.62]
var last_ui := -1
var source := -1
var history := []
var source_family := -1
var input_index := 0
const LONG_MARKS := [0.0,0.2,0.4,0.6,0.8]

@onready var theatre = %Theatre.get_node("%Action")
@onready var book = %Book
@onready var score = %Score
var entries: Array
var marks := []
var notes := {}
var seen := []
var current := 0
var step := 0
var time := 0.0
var speed := 0
var playing := true
var continuous := false
var sound := false
var scrubbing := false
var resume_drag := false
var seconds := 9.0
var pending_write := 0.0
var testing := false
var road := preload("res://art/road.gd").new()
var resume_road := false

func _ready():
	entries = Catalogue.read()
	theatre.catalogue = entries
	road.z_index = 2
	theatre.add_child(road)
	if entries.is_empty():
		return
	%Logo.texture = Pixel.sprite("moth")
	if Engine.is_editor_hint():
		present(0)
		scrub(0.842)
		set_process(false)
		return
	load_visit()
	book.setup(entries,marks,notes)
	book.selected.connect(open_at)
	book.related.connect(open_related)
	book.dismissed.connect(close_book)
	book.notes_changed.connect(queue_save)
	%Library.pressed.connect(browse.bind(false))
	%Pinned.pressed.connect(browse.bind(true))
	%Read.pressed.connect(read_chain)
	%Next.pressed.connect(advance.bind(1))
	%Previous.pressed.connect(advance.bind(-1))
	%Shuffle.pressed.connect(shuffle)
	%Mistake.pressed.connect(replay)
	%Solution.pressed.connect(solution)
	%Save.pressed.connect(favorite)
	%Play.pressed.connect(toggle)
	%Replay.pressed.connect(replay)
	%Speed.pressed.connect(change_speed)
	%Autoplay.pressed.connect(auto)
	%Audio.pressed.connect(toggle_audio)
	%Seek.drag_started.connect(start_drag)
	%Seek.drag_ended.connect(finish_drag)
	%Seek.value_changed.connect(scrub)
	%GoToSource.pressed.connect(inspect_lesson)
	%Back.pressed.connect(return_from_lesson)
	for j in 5:
		%Inputs.get_child(j).pressed.connect(jump_to_input.bind(j))
	for j in 6:
		%Timeline.get_child(j).pressed.connect(pick.bind(j))
	for button in find_children("*","Button",true,false):
		if not book.is_ancestor_of(button):
			button.focus_mode = Control.FOCUS_NONE
	%Seek.focus_mode = Control.FOCUS_NONE
	score.enabled = sound
	present(step)


func present(index: int):
	step = clampi(index,0,5)
	%Back.visible = not history.is_empty()
	if %Back.visible:
		var prev: Dictionary = history.back()
		%Back.text = "←   Back to %02d   /   room %d" % [prev.family+1,prev.step+1]
		%Back.tooltip_text = entries[prev.family].name+" • "+entries[prev.family].rooms[prev.step].name
	var family: Dictionary = entries[current]
	var room: Dictionary = family.rooms[step]
	road.prepare(family.slug,step)
	%Folio.text = "MECHANIC  %02d / %02d       •       ROOM  %d / 6       /       %s" % [current+1,entries.size(),step+1,room.name.to_upper()]
	%Library.text = "All mechanics   /   %d" % entries.size()
	%Title.text = family.name
	%Goal.text = room.goal
	fit(%Title,36,26)
	fit(%Goal,19,15)
	%Ability.text = room.tell
	fit_wrapped(%Ability,18,14)
	%Principle.text = family.idea
	%Principle.visible = not %Back.visible
	fit_wrapped(%Principle,18,15)
	for j in 6:
		%Timeline.get_child(j).show_beat(family.rooms[j],j,step==j)
	seconds = 34.0 if step==5 else 22.0
	if current not in seen:
		seen.append(current)
	bookmark_label()
	replay()
	if not Engine.is_editor_hint():
		score.chime(current%5+1)
		queue_save()

# In a failure, keep the setup visible, then distinguish the bad input
# from its continuing consequence. Rewind uses the identical broken take.
func cue():
	var room: Dictionary = entries[current].rooms[step]
	var fail := time<REWIND_END
	var rewinding := fail and time>=FAIL_END
	var position := clampf((time-REWIND_END)/(1.0-REWIND_END),0.0,1.0)
	if fail:
		position = 1.0-smoothstep(FAIL_END,REWIND_END,time) if rewinding else minf(1,time/0.314)
	var windows := LONG_MARKS if step==5 else MARKS
	input_index = 0
	for k in windows.size():
		if position>=windows[k]:
			input_index = k
	var state := 5 if rewinding else (input_index if fail else input_index+6)
	if state!=last_ui:
		if last_ui<0 or (last_ui<=5)!=(state<=5):
			theatre.stage(current,step,room.biome,fail,entries[current].foreshadow)
		last_ui = state
		refresh_input(room,fail,rewinding)
	var begin: float = windows[input_index]
	var end: float = windows[input_index+1] if input_index+1<windows.size() else 1.0
	%Meter.size.x = clampf((position-begin)/(end-begin),0,1)*(%Ribbon.size.x-18)
	%Meter.visible = not rewinding
	theatre.seek(position)
	%Seek.set_value_no_signal(time)

func refresh_input(room: Dictionary, fail: bool, rewinding: bool):
	var move: Dictionary = room.moves[input_index]
	var wrong := fail and input_index+1>=int(room.at)
	var aftermath := wrong and input_index+1>int(room.at)
	var heading: String = room.wrong if wrong else move.keys
	var tint := Color("ffac93") if fail else Color("83ead3")
	%Mistake.set_pressed_no_signal(fail)
	%Solution.set_pressed_no_signal(not fail)
	%Step.text = ("MISTAKE" if wrong else "SETUP") if fail else "SOLUTION"
	%Step.text += "   %d/%d" % [input_index+1,room.moves.size()]
	%Beat.text = heading
	%Explanation.text = room.reason if wrong else move.action
	%Input.text = ("×   " if wrong else "›   ") + heading.to_upper()
	if aftermath:
		%Step.text = "WHAT WENT WRONG"
	if rewinding:
		%Step.text = "REWIND"
		%Beat.text = "Try again"
		%Input.text = "‹‹   REWIND"
		%Explanation.text = room.reason
		tint = Color("f6ce84")
	source_family = current
	source = int(move.get("from",-1))
	if source<0:
		for i in step:
			if entries[current].rooms[i].name==room.place:
				source = i
	if source>=0:
		%AbilityLabel.text = "LEARNED IN  %02d   /   %s  ↗" % [source+1,entries[current].rooms[source].name.to_upper()]
	else:
		%AbilityLabel.text = "LEARNED AT   /   "+room.place.to_upper()
	%Ability.text = entries[current].rooms[source].insight if step==5 and source>=0 else room.tell
	if step==5 and (wrong or rewinding):
		%Ability.text = room.tell
		%AbilityLabel.text = "THE OLD CLUE   /   "+entries[current].rooms[0].name.to_upper()
		source = 0
	if room.has("partner") and step!=5:
		source_family = room.partner
		source = int(room.link[1])
		%AbilityLabel.text = "PAIR WITH  /  %s  ↗" % entries[source_family].name.to_upper()
	if source>=0:
		%GoToSource.tooltip_text = entries[source_family].name+" • "+entries[source_family].rooms[source].name
	fit_wrapped(%Ability,18,14)
	%GoToSource.visible = source>=0
	fit(%AbilityLabel,16,12)
	for k in 5:
		var chip: Button = %Inputs.get_child(k)
		chip.visible = k<room.moves.size()
		chip.set_pressed_no_signal(k==input_index and not rewinding)
		if chip.visible:
			chip.tooltip_text = "Watch solution input %d   ·   %s" % [k+1,room.moves[k].keys]
	%Meter.color = tint
	for label in [%Input,%Step]:
		label.add_theme_color_override("font_color",tint)
	fit(%Step,16,13)
	fit(%Input,20,14)
	%Ribbon.size.x = %Input.get_theme_font("font").get_string_size(%Input.text,0,-1,%Input.get_theme_font_size("font_size")).x+38
	fit(%Beat,27,15)
	fit_wrapped(%Explanation,20,15)
	if not Engine.is_editor_hint() and playing and not scrubbing:
		if rewinding:
			score.chime(0,-24)
		elif entries[current].slug != "thread":
			score.chime(1 if wrong else 3+input_index*2,-24)

func inspect_lesson():
	if source<0:
		return
	visit(source_family,source)

func open_related(index: int, beat: int):
	close_book()
	visit(index,beat)

func visit(index: int, beat: int):
	history.append({"family":current,"step":step,"time":time,"playing":playing})
	current = index
	present(beat)

func return_from_lesson():
	if history.is_empty():
		return
	var prior: Dictionary = history.pop_back()
	current = prior.family
	present(prior.step)
	scrub(prior.time)
	playing = prior.playing and time<1
	transport()

func jump_to_input(k: int):
	var windows := LONG_MARKS if step==5 else MARKS
	k = clampi(k,0,windows.size()-1)
	playing = true
	scrub(REWIND_END+(1.0-REWIND_END)*float(windows[k])+0.00001)
	transport()

func solution():
	jump_to_input(0)

func fit(label: Label, large: int, small: int):
	var font := label.get_theme_font("font")
	var size := large
	while size>small and font.get_string_size(label.text,0,-1,size).x > label.size.x-1:
		size -= 1
	label.add_theme_font_size_override("font_size",size)

func fit_wrapped(label: Label, large: int, small: int):
	var font := label.get_theme_font("font")
	var size := large
	while size > small:
		var measure := font.get_multiline_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,label.size.x-3,size)
		if measure.y + 4*(ceili(measure.y/font.get_height(size))-1) <= label.size.y:
			break
		size -= 1
	label.add_theme_font_size_override("font_size",size)

func bookmark_label():
	%Save.set_pressed_no_signal(current in marks)
	%Save.text = "★   Saved" if current in marks else "☆   Save"
	%Pinned.text = "★   Saved   %d" % marks.size()

func favorite():
	if current in marks:
		marks.erase(current)
	else:
		marks.append(current)
		score.chime(8)
	bookmark_label()
	queue_save()

func transport():
	%Play.text = "Pause" if playing and not scrubbing else "Play"
	%Seek.set_value_no_signal(time)
	%Speed.text = str(SPEEDS[speed]).trim_suffix(".0")+"×"
	%Autoplay.set_pressed_no_signal(continuous)
	%Audio.set_pressed_no_signal(sound)
	%Audio.text = "Sound on" if sound else "Sound off"

func toggle():
	if time>=1.0:
		replay()
		return
	playing = not playing
	transport()

func replay():
	last_ui = -1
	playing = true
	scrub(0)
	transport()

func change_speed():
	speed = (speed+1)%SPEEDS.size()
	transport()
	queue_save()

func toggle_audio():
	sound = not sound
	score.enabled = sound
	score.chime(6)
	transport()
	queue_save()

func auto():
	continuous = not continuous
	transport()
	queue_save()

func start_drag():
	resume_drag = playing
	scrubbing = true
	transport()

func finish_drag(_changed: bool):
	scrubbing = false
	playing = resume_drag and time<1
	transport()

func scrub(amount: float):
	time = amount
	cue()

func advance(direction: int):
	history.clear()
	current = posmod(current+direction,entries.size())
	present(0)

func shuffle():
	history.clear()
	var candidates := []
	for i in entries.size():
		if i not in seen:
			candidates.append(i)
	if candidates.is_empty():
		seen.clear()
		seen.append(current)
		advance(randi_range(1,entries.size()-1))
		return
	current = candidates.pick_random()
	present(0)

func pick(slot: int):
	history.clear()
	present(slot)

func browse(saved: bool):
	book.open_index(current,saved)

func read_chain():
	book.open_reader(current,step)

func open_at(index: int, beat: int):
	close_book()
	history.clear()
	current = index
	present(beat)

func close_book():
	book.hide()
	get_viewport().gui_release_focus()
	write_visit()

func _process(dt: float):
	if Engine.is_editor_hint() or entries.is_empty():
		return
	if pending_write>0:
		pending_write -= dt
		if pending_write<=0:
			write_visit()
	if not playing or book.visible or scrubbing:
		return
	var prior: float = theatre.play.t
	scrub(minf(1,time+minf(dt,0.15)*SPEEDS[speed]/seconds))
	if sound and (time<FAIL_END or time>=REWIND_END):
		score.effect(entries[current].slug,step,theatre.play.bad,prior,theatre.play.t)
	if time>=1:
		if continuous and step<5 and history.is_empty():
			present(step+1)
		else:
			playing = false
			transport()
			score.chime(9)

func draw_road(event: InputEvent) -> bool:
	if not road.visible or book.visible or scrubbing:
		return false
	if not (event is InputEventMouseButton or event is InputEventMouseMotion):
		return false
	var panel: Control = %Theatre
	var local: Vector2 = panel.get_global_transform_with_canvas().affine_inverse() * event.position
	var p: Vector2 = local*Vector2(300,160)/panel.size
	if event is InputEventMouseMotion:
		if road.held:
			road.move_pen(p)
		return road.held
	if event.button_index!=MOUSE_BUTTON_RIGHT:
		return false
	if event.pressed and Rect2(Vector2.ZERO,panel.size).has_point(local):
		resume_road = playing
		playing = false
		road.begin(p)
		transport()
	elif not event.pressed and road.held:
		playing = resume_road
		if road.end(p):
			visit(0,5)
			solution()
			score.chime(11)
		transport()
	else:
		return false
	return true

func _input(event: InputEvent):
	if not Engine.is_editor_hint() and draw_road(event):
		get_viewport().set_input_as_handled()
		return
	if road.held:
		return
	if Engine.is_editor_hint() or not event is InputEventKey or not event.pressed or event.echo:
		return
	if book.visible:
		match event.keycode:
			KEY_ESCAPE: close_book()
			KEY_PAGEUP:
				if book.get_node("%Index").visible: book.turn_page(-1)
			KEY_PAGEDOWN:
				if book.get_node("%Index").visible: book.turn_page(1)
			_: return
		get_viewport().set_input_as_handled()
		return
	match event.keycode:
		KEY_LEFT: advance(-1)
		KEY_RIGHT: advance(1)
		KEY_UP: pick(posmod(step-1,6))
		KEY_DOWN: pick((step+1)%6)
		KEY_TAB,KEY_SLASH: browse(false)
		KEY_SPACE: toggle()
		KEY_COMMA: jump_to_input(input_index-1)
		KEY_PERIOD: jump_to_input(input_index+1)
		KEY_HOME: replay()
		KEY_R: shuffle()
		KEY_F: favorite()
		KEY_M: toggle_audio()
		KEY_A: auto()
		KEY_V: solution()
		KEY_N: read_chain()
		KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6: pick(event.keycode-KEY_1)
		KEY_F11:
			var full := get_window().mode == Window.MODE_FULLSCREEN
			get_window().mode = Window.MODE_WINDOWED if full else Window.MODE_FULLSCREEN
		_: return
	get_viewport().set_input_as_handled()

func queue_save():
	pending_write = 0.38

func _exit_tree():
	if not Engine.is_editor_hint() and is_instance_valid(book):
		write_visit()

func write_visit():
	if testing:
		return
	pending_write = 0
	var file := ConfigFile.new()
	# Slugs keep marks and annotations attached to their own mechanism across edits.
	file.load(PREFS)
	var home: Dictionary = history.front() if not history.is_empty() else {"family":current,"step":step}
	var values := {"slug": entries[home.family].slug,"step":home.step,
		"saved":marks.map(func(i): return entries[i].slug),
		"seen":seen.map(func(i): return entries[i].slug),
		"notes":{} ,
		"speed":speed,"continuous":continuous,"sound":sound}
	for i in notes:
		values.notes[entries[i].slug] = notes[i]
	for field in values:
		file.set_value("atlas",field,values[field])
	var result := file.save(PREFS)
	book.confirm_write(result==OK)

func load_visit():
	if testing:
		return
	var file := ConfigFile.new()
	if file.load(PREFS) != OK:
		return
	var legacy := not file.has_section("atlas")
	var section := "reader" if legacy else "atlas"
	var slugs := entries.map(func(item): return item.slug)
	current = maxi(0,slugs.find(file.get_value(section,"slug","thread")))
	if not legacy or file.get_value(section,"chain",0)==0:
		step = clampi(file.get_value(section,"step",0),0,5)
	speed = clampi(file.get_value(section,"speed",0),0,SPEEDS.size()-1)
	continuous = file.get_value(section,"continuous",false)
	sound = file.get_value(section,"sound",false)
	var memos: Dictionary = file.get_value(section,"notes",{})
	# Only Red Thread has a counterpart in the old numeric catalogue.
	for i in range(1 if legacy else entries.size()):
		var key = 0 if legacy else slugs[i]
		if key in memos:
			notes[i] = memos[key]
		if key in file.get_value(section,"saved",[]):
			marks.append(i)
		if key in file.get_value(section,"seen",[]):
			seen.append(i)
