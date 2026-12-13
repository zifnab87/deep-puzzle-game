extends Control
## Opening menu and pause menu share a page of six keyboard-navigable buttons.
## A manual slot is a snapshot. Play always continues in the autosave.
const State = preload("res://catalogue.gd")
signal graphics_changed
signal resumed
signal controls_requested
signal session_requested(state)
signal quit_requested

@onready var buttons := [%Continue, %Save, %Load, %Controls, %NewGame, %Quit]
@onready var heading: Label = %Heading
@onready var summary: Label = %Summary
@onready var status: Label = %Status
var game: State
var page := ""
var startup := true
var pending_slot := -1
var source := ""

func setup(state: State):
	game = state
	%Graphics.pressed.connect(toggle_graphics)
	for i in buttons.size():
		buttons[i].pressed.connect(choose.bind(i))

func toggle_graphics():
	game.light_graphics = not game.light_graphics
	game.save()
	graphics_changed.emit()
	update_graphics_label()
	status.text = "Lighter rendering for smoother movement." if game.light_graphics else "Full resolution, soft shadows and smooth edges."

func update_graphics_label():
	%Graphics.text = "Graphics    ·    " + ("Light" if game.light_graphics else "Quality")

func open(first := false):
	startup = first
	show()
	home()
	if game.read_error:
		status.text = "Autosave unreadable. Load a slot or start a new game."

func row(i: int, title: String, enabled := true):
	var button: Button = buttons[i]
	button.text = title
	button.visible = not title.is_empty()
	button.disabled = not enabled
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if enabled else Control.CURSOR_ARROW

func home(message := ""):
	for button in buttons:
		button.remove_theme_font_size_override("font_size")
	page = "home"
	%Graphics.show()
	update_graphics_label()
	heading.text = "Numerarium"
	summary.text = "%s    ·    %d / %d filed    ·    %d in hand" % [
		"Observatory" if game.floor_id else "Great Hall",
		game.earned,game.required,game.bag.size()]
	var entry := "Continue" if game.restored else "Enter the hall"
	row(0,entry if startup else "Resume",not game.read_error)
	row(1,"Save game",not game.read_error)
	row(2,"Load game")
	row(3,"How to play",not game.read_error)
	row(4,"New game")
	row(5,"Quit" if game.read_error else "Save and quit")
	status.text = message if message else "Progress saves automatically. Esc returns here."
	if not game.read_error:
		buttons[0].grab_focus()
	else:
		buttons[2].grab_focus()

func slot_path(index: int) -> String:
	var name := "previous" if index == 3 else "slot_%d" % (index+1)
	return game.storage.get_basename() + "_" + name + ".cfg"

func slot_title(index: int) -> String:
	var path := slot_path(index)
	var label := "Previous" if index == 3 else "Slot %d" % (index+1)
	if not FileAccess.file_exists(path):
		return label + "     ·     Empty"
	var file := ConfigFile.new()
	if file.load(path) != OK or not file.get_value("hall","filed") is Dictionary:
		return label + "     ·     Unreadable"
	var stamp: String = file.get_value("hall","time","")
	return "%s   ·   %d filed   ·   %s" % [label,file.get_value("hall","filed").size(),stamp.left(16)]

func slots(operation: String):
	page = operation
	%Graphics.hide()
	var saving := operation == "save"
	heading.text = "Save game" if saving else "Load game"
	summary.text = "Keep a copy of this visit." if saving else "Choose a visit to resume."
	for i in 4:
		var available := FileAccess.file_exists(slot_path(i))
		var shown := i < 3 or (not saving and available)
		row(i, slot_title(i) if shown else "", saving or available)
		buttons[i].add_theme_font_size_override("font_size",17)
	row(4,"")
	row(5,"Back")
	status.text = "Manual saves stay unchanged as you play." if saving else "Your current visit will move to Previous."
	for button in buttons:
		if button.visible and not button.disabled:
			button.grab_focus()
			break

func confirm(operation: String, question: String, button: String):
	page = operation
	%Graphics.hide()
	heading.text = "Are you sure?"
	summary.text = question
	for i in buttons.size():
		row(i,"")
	row(1,button)
	row(2,"Cancel")
	status.text = "Manual slots will stay intact." if operation != "overwrite" else "This replaces the selected slot."
	buttons[2].grab_focus()

func back():
	match page:
		"home":
			if not game.read_error:
				resumed.emit()
		"overwrite": slots("save")
		"restore": slots("load")
		_: home()

func choose(i: int):
	match page:
		"home":
			match i:
				0: resumed.emit()
				1: slots("save")
				2: slots("load")
				3: controls_requested.emit()
				4: confirm("new","Start at zero? This visit will move to Previous.","Start a new game")
				5: quit_requested.emit()
		"save","load":
			if i == 5:
				home()
				return
			pending_slot = i
			source = slot_path(i)
			if page == "load":
				confirm("restore",slot_title(i),"Load this visit")
			elif FileAccess.file_exists(source):
				confirm("overwrite",slot_title(i),"Replace this save")
			else:
				save_slot()
		"overwrite","restore","new":
			if i != 1:
				back()
			elif page == "overwrite":
				save_slot()
			else:
				replace_session()

func save_slot():
	if game.write_to(source) == OK:
		home("Saved to slot %d." % (pending_slot+1))
	else:
		home("Could not save. Your current visit is still open.")

func replace_session():
	var next := State.new(page == "new", source)
	if page == "restore" and not next.restored:
		home("That save could not be read. Your visit is unchanged.")
		return
	if page == "new":
		next.light_graphics = game.light_graphics
		next.muted = game.muted
		next.sensitivity = game.sensitivity
	next.testing = game.testing
	next.storage = game.storage
	if not game.read_error and game.write_to(slot_path(3)) != OK:
		home("Could not back up this visit. Nothing changed.")
		return
	if next.write_to(game.storage) != OK:
		home("Could not write the autosave. Your visit is unchanged.")
		return
	session_requested.emit(next)
