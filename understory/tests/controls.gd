extends SceneTree
## Exercise the same scene a player launches, including keyboard dispatch, click
## bindings, demo takeover, every frame of every puzzle route, and the archive.
var view
var errors = 0

func _initialize():
	call_deferred("run")

func check(test, why):
	if not test:
		printerr("CHECK FAILED  ",why)
		errors += 1

func press(key,unicode=0):
	for down in [true,false]:
		var event = InputEventKey.new()
		event.keycode = key
		event.pressed = down
		event.unicode = unicode
		root.push_input(event,true)

func run():
	view = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	view.testing = true
	root.add_child(view)
	await process_frame
	view.set_process(false)
	check(view.id==1 and view.g.h.x==1,"starts in Lantern Reef")
	check(view.actions[3].text.begins_with("N") and view.actions[4].text.begins_with("Enter") and view.actions[5].text.begins_with("M"),"click targets match bindings")
	check(view.stage.get_viewport().size==Vector2i(300,160),"pixel viewport")
	press(KEY_D)
	press(KEY_D)
	check(view.g.h.x==2 and view.g.s.turn==1,"closed leaf blocks boots")
	press(KEY_RIGHT)
	press(KEY_D)
	check(view.g.h.x==3,"moth opens a neighbour")
	press(KEY_U)
	check(view.g.h.x==2,"undo")
	press(KEY_R)
	press(KEY_V)
	press(KEY_P)
	check(view.demo and view.paused,"pause demo")
	press(KEY_N)
	check(view.g.h.x==2,"single step")
	press(KEY_U)
	check(view.g.h.x==1 and view.cursor==0,"rewind demo")
	press(KEY_N)
	press(KEY_RIGHT)
	check(not view.demo and view.g.h.x==2 and view.g.m.x==2,"take over mid-run")
	for k in [KEY_D,KEY_RIGHT,KEY_D,KEY_D]: press(k)
	check(view.g.won() and not view.complete(1,0),"demo does not claim progress")
	press(KEY_R)
	for k in [KEY_D,KEY_RIGHT,KEY_D,KEY_RIGHT,KEY_D,KEY_D]: press(k)
	check(view.complete(1,0),"unaided solve counts")
	press(KEY_ENTER)
	check(view.trial==1,"next room")
	press(KEY_H)
	check(view.hint==1,"clue")
	press(KEY_H)
	check(view.hint==2,"explanation")
	press(KEY_TAB)
	press(KEY_4,52)
	press(KEY_5,53)
	press(KEY_ENTER)
	check(view.id==44 and view.trial==0,"find 45")
	press(KEY_BRACKETLEFT)
	check(view.id==43,"previous study")
	press(KEY_T)
	for i in 6:
		press(KEY_1+i)
		for j in 2:
			press(KEY_H)
			view._process(6.7)
			await process_frame
	check(view.archive,"original thread")
	press(KEY_T)
	view.open(1,0)
	view.keys.d.pressed.emit()
	check(view.g.h.x==2,"click an action")
	press(KEY_J)
	check(view.demo and view.bonus,"secret replay")
	for k in view.Book.UNDERPATH: view._process(4.0)
	check(view.g.won() and view.g.h==view.g.HIDDEN,"rose exit")
	check(not view.memory.get_value("options","rose",false),"secret demo cannot claim a discovery")
	press(KEY_R)
	for k in view.Book.UNDERPATH: press(view.KEYS.find_key(k))
	check(view.g.won() and view.memory.get_value("options","rose",false),"the rose is reachable from keys")
	var attempts = 0
	var counted = 0
	for n in view.items.size():
		for page in 6:
			view.open(n,page)
			view.watch()
			check(view.labels.law.get_line_count()<=4,"sidebar text fits")
			check(view.cursor==0,"clue comes first")
			view._process(0.1)
			check(view.cursor==0,"demo watches before moving")
			for k in view.level.route:
				view._process(3.0)
				attempts += 1
				if view.g.s.turn!=view.cursor:
					check(false,str([n+1,page+1,k,view.note]))
					break
			check(view.g.won() and not view.demo,str([n+1,page+1,"demo failed"]))
			view._process(1.0)
			counted += 1
			await process_frame
	print(counted," in-scene demos, ",attempts," actions. Input & replay failures = ",errors)
	quit(1 if errors else 0)
