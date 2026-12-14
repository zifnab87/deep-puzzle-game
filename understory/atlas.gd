extends Control
const Book = preload("res://fieldbook/catalogue.gd")
const Garden = preload("res://game/garden.gd")
const WHITE = Color("fff3d6")
const GOLD = Color("ffd085")
const SEA = Color("80f4cb")
const MUTED = Color("abc2ca")
const PANEL = Color("142432")
const DARK = Color("0a141f")
const CORAL = Color("ff987b")
const FILE = "user://crossings.cfg"
const KEYS = {KEY_W:"w",KEY_A:"a",KEY_S:"s",KEY_D:"d",KEY_UP:"U",KEY_DOWN:"D",
	KEY_LEFT:"L",KEY_RIGHT:"R",KEY_SPACE:"p",KEY_C:"c",KEY_E:"e",KEY_X:"x"}
const DISPLAY = {"w":"W","a":"A","s":"S","d":"D","U":"↑","D":"↓","L":"←","R":"→","x":"X","e":"E","p":"Space","c":"C"}
const VERB = {"w":"Walk up","a":"Walk left","s":"Walk down","d":"Walk right","U":"Fly up","D":"Fly down","L":"Fly left","R":"Fly right",
	"e":"Wait one beat","p":"Pluck","c":"Recall the moth","x":"Pin thread"}
@onready var stage = $Theatre/Miniature/Action
@onready var music = $Music
var items = Book.read()
var thread = JSON.parse_string(FileAccess.get_file_as_string("res://fieldbook/thread.json"))
var id = 1
var trial = 0
var level
var g
var bonus = false
var demo = false
var paused = false
var assisted = false
var cursor = 0
var delay = 0.0
var hint = 0
var last = ""
var note = ""
var memory = ConfigFile.new()
var testing = false
var archive = false
var wrong = false
var film = 0.0
var secret_btn
var library
var catalogue = []
var filter = ""
var selection = 0
var labels = {}
var keys = {}
var tabs = []
var actions = []
var serif = SystemFont.new()
var body = SystemFont.new()
var repeat = ""
var hold = 0.0

func _ready():
	serif.font_names = PackedStringArray(["Georgia","DejaVu Serif"])
	serif.font_weight = 700
	body.font_names = PackedStringArray(["Segoe UI","DejaVu Sans"])
	body.font_weight = 500
	if not testing and FileAccess.file_exists(FILE): memory.load(FILE)
	music.enabled = memory.get_value("options","music",true)
	shell()
	make_index()
	open(id,trial)

func panel(parent,box,color):
	var bg = ColorRect.new()
	bg.position = box.position
	bg.size = box.size
	bg.color = color
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(bg)
	return bg

func caption(parent,n,x,y,w,height,sz,hue=WHITE,title=false):
	var label = Label.new()
	label.position = Vector2(x,y)
	label.size = Vector2(w,height)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font",serif if title else body)
	label.add_theme_font_size_override("font_size",sz)
	label.add_theme_color_override("font_color",hue)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	labels[n] = label
	return label

func style(bg,edge):
	var box = StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(7)
	return box

func button(parent,txt,x,y,w,ht,cb,sz=18):
	var btn = Button.new()
	btn.text = txt
	btn.position = Vector2(x,y)
	btn.size = Vector2(w,ht)
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font",body)
	btn.add_theme_font_size_override("font_size",sz)
	btn.add_theme_stylebox_override("hover",style(Color("284558"),SEA))
	btn.add_theme_stylebox_override("pressed",style(Color("395565"),GOLD))
	btn.add_theme_color_override("font_hover_color",WHITE)
	btn.pressed.connect(cb)
	parent.add_child(btn)
	tint(btn,false)
	return btn

func tint(btn,on):
	btn.add_theme_color_override("font_color",SEA if on else WHITE)
	btn.add_theme_stylebox_override("normal",style(Color("1d4746") if on else Color("192c3b"),SEA if on else Color("304655")))

func say(key,text,hue=null):
	labels[key].text = text
	if hue!=null: labels[key].add_theme_color_override("font_color",hue)

func shell():
	var background = panel(self,Rect2(0,0,1600,900),DARK)
	move_child(background,0)
	panel(self,Rect2(30,98,1204,2),Color("355052"))
	panel(self,Rect2(30,740,1204,2),Color("355052"))
	button(self,"Tab   /   Index",32,26,164,50,show_index,19)
	caption(self,"name",224,10,630,48,31,WHITE,true)
	secret_btn = button(self,"J   Secret",771,28,122,45,secret)
	caption(self,"room",225,57,670,30,18,MUTED)
	button(self,"[   Prev",907,28,102,45,change.bind(-1))
	button(self,"Next   ]",1020,28,102,45,change.bind(1))
	button(self,"T   Reel",1133,28,99,45,toggle_archive)
	for i in 6:
		tabs.append(button(self,str(i+1),1258+i*53,28,45,45,choose.bind(i),19))
	panel(self,Rect2(1256,100,312,640),PANEL)
	caption(self,"goal",1275,112,274,35,19,SEA)
	caption(self,"law",1275,149,274,118,19)
	panel(self,Rect2(1276,276,272,1),Color("334758"))
	caption(self,"walk",1276,288,270,27,17,MUTED)
	caption(self,"fly",1276,372,270,27,17,MUTED)
	for k in "wasdULDR":
		var i = "wasdULDR".find(k)
		keys[k] = button(self,DISPLAY[k],1276+(i%4)*69,320+(i/4)*83,62,43,manual.bind(k),22)
	keys.p = button(self,"Space   Pluck",1276,464,155,42,manual.bind("p"))
	keys.e = button(self,"E  Wait",1439,464,110,42,manual.bind("e"))
	keys.c = button(self,"C  Recall",1276,515,125,42,manual.bind("c"))
	keys.x = button(self,"X  Pin",1409,515,140,42,manual.bind("x"))
	button(self,"U   Undo",1276,576,131,43,undo)
	button(self,"R   Retry",1416,576,133,43,retry)
	actions.append(button(self,"H   Hint",1276,632,131,43,more))
	actions.append(button(self,"V   Demo",1416,632,133,43,watch))
	actions.append(button(self,"P   Pause",1276,685,131,40,pause_demo,17))
	actions.append(button(self,"N   Step",1416,685,133,40,one,17))
	caption(self,"mode",32,758,1198,31,18,SEA)
	caption(self,"note",32,792,1198,68,22)
	caption(self,"foot",32,860,1210,31,16,MUTED)
	actions.append(button(self,"Enter   Continue",1256,765,312,52,advance_room,20))
	actions.append(button(self,"M   Sound",1256,829,148,42,sound,16))
	button(self,"?   Help",1415,829,153,42,help_page,16)
	say("walk","WALK     /     Traveller")
	say("fly","FLY     /     Moth")

func make_index():
	library = panel(self,Rect2(0,0,1600,900),DARK)
	library.mouse_filter = Control.MOUSE_FILTER_STOP
	library.visible = false
	caption(library,"index",45,18,1270,56,31,WHITE,true)
	button(library,"Esc   Close",1360,24,186,45,close_index)
	for n in items.size():
		var b = button(library,"",45+(n/17)*505,100+(n%17)*43,489,38,go.bind(n),18)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		catalogue.append(b)
	caption(library,"find",45,842,1500,45,19,MUTED)

func show_index():
	repeat = ""
	filter = ""
	selection = id
	library.show()
	index_update()

func index_update():
	var solved = 0
	var matches = []
	for n in items.size():
		var count = 0
		for i in 6:
			if complete(n,i): count += 1
		solved += count
		var text = "  %02d    %s    ·    %d/6" % [n+1,items[n].name,count]
		catalogue[n].text = text
		var found = filter.is_empty() or (filter.is_valid_int() and (int(filter)==n+1 or str(n+1).begins_with(filter))) or (not filter.is_valid_int() and filter.to_lower() in items[n].name.to_lower())
		catalogue[n].visible = found
		if found: matches.append(n)
	if selection not in matches: selection = matches[0] if matches else -1
	for n in items.size():
		tint(catalogue[n],n==selection)
	say("index","Understory    /    %d of 306 crossings" % solved+("     ·     Rose found" if memory.get_value("options","rose",false) else ""))
	say("find","Type a name or number    ·    Arrows to browse    ·    Enter to visit    ·    Backspace to erase     /     "+filter)

func close_index():
	library.hide()

func go(n):
	close_index()
	open(n,0)

func look_up(event):
	var code = event.keycode
	if code in [KEY_ESCAPE,KEY_TAB]:
		close_index()
	elif code in [KEY_ENTER,KEY_KP_ENTER]:
		if selection>=0: go(selection)
	elif code in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]:
		for i in items.size():
			selection = posmod(selection+{KEY_UP:-1,KEY_DOWN:1,KEY_LEFT:-17,KEY_RIGHT:17}[code],items.size())
			if catalogue[selection].visible: break
	elif code==KEY_BACKSPACE:
		filter = filter.left(-1)
		selection = -1
	elif event.unicode>=32 and filter.length()<24:
		filter += char(event.unicode)
		selection = int(filter)-1 if filter.is_valid_int() else -1
	index_update()

func complete(n,i):
	return memory.get_value("clear","%s_%s"%[n,i],false)

func save():
	if not testing: memory.save(FILE)

func open(n,page):
	archive = false
	id = posmod(n,items.size())
	trial = posmod(page,6)
	level = Book.build(items,id,trial)
	retry()

func retry():
	bonus = false
	demo = false
	paused = false
	assisted = false
	delay = 0
	hint = 0
	repeat = ""
	cursor = 0
	last = ""
	note = ""
	if archive:
		film = 0
		stage.original(trial,film,wrong,thread)
	else:
		g = Garden.new(level)
		stage.open(level,g)
	refresh()

func change(amount):
	open(id+amount,0)

func choose(n):
	if archive:
		trial = n
		retry()
	else: open(id,n)

func advance_room():
	if trial==5: open(id+1,0)
	else: choose(trial+1)

func sound():
	music.enabled = not music.enabled
	memory.set_value("options","music",music.enabled)
	music.chime(7)
	save()
	refresh()

func toggle_archive():
	if archive:
		open(id,trial)
		return
	archive = true
	wrong = false
	retry()

func help_page():
	say("mode","FIELD NOTES    /    Every button can also be clicked")
	say("note","Walk on stone to the white flower. Fly your moth over water. Space plucks the line between you. X starts and ends a recording. E lets a beat pass.")
	say("foot","H cycles clue, explanation and hide. V starts a demo. N steps through. Play a move to take over. T opens the original Red Thread films.")

func more():
	if archive:
		wrong = not wrong
		retry()
		return
	hint = (hint+1)%3
	refresh()

func watch():
	if archive:
		wrong = false
		retry()
	elif demo:
		demo = false
		paused = false
		refresh()
	else:
		retry()
		assisted = true
		demo = true
		delay = 2.5
		refresh()

func secret():
	if archive or id!=1 or trial!=0: return
	retry()
	bonus = true
	assisted = true
	demo = true
	delay = 3.2
	refresh()

func route():
	return Book.UNDERPATH if bonus else level.route

func pause_demo():
	if g.won() and not archive: return
	if not archive and not demo: watch()
	paused = not paused
	refresh()

func one():
	if archive:
		paused = true
		film = minf(1,film+0.07)
		stage.original(trial,film,wrong,thread)
		refresh()
		return
	if not demo: watch()
	paused = true
	play_next()

func play_next():
	if cursor<route().length():
		var k = route()[cursor]
		cursor += 1
		perform(k)
		delay = 0.62 if k in "wasdUDLR" else 0.95
		if g.won():
			demo = false
			paused = false
	refresh()

func manual(k):
	if archive or g.won(): return
	demo = false
	paused = false
	perform(k)
	refresh()

func perform(k):
	var before = g.s.duplicate(true)
	var ok = g.step(k)
	stage.move(before,k,ok)
	last = k
	note = g.feedback
	if not ok: repeat = ""
	if g.won():
		repeat = ""
		if not assisted:
			if g.s.eclipse and g.h==g.HIDDEN: memory.set_value("options","rose",true)
			memory.set_value("clear","%s_%s"%[id,trial],true)
			save()
	if g.won() or k in "pxc" or not ok or before.mem!=g.s.mem:
		music.chime(10 if g.won() else (0 if not ok else 4+g.s.turn%5))

func undo():
	repeat = ""
	if archive:
		paused = true
		film = maxf(0,film-0.07)
		stage.original(trial,film,wrong,thread)
	elif g.undo():
		stage.open(level,g)
		if demo:
			paused = true
			cursor = maxi(0,cursor-1)
		last = ""
		note = "One step back."
	refresh()

func context():
	if g.trial>=3 and g.h in [g.PIN,g.SEAM]:
		return -1
	return 1 if g.h.x>6 else 0

func refresh():
	secret_btn.visible = not archive and id==1 and trial==0
	for i in 6:
		tint(tabs[i],trial==i)
		tabs[i].text = str(i+1)+("·" if not archive and complete(id,i) else "")
	for k in keys:
		tint(keys[k],not archive and last==k)
		keys[k].disabled = archive
	keys.x.text = "X  Release" if g.s.sewing else "X  Pin"
	actions[0].text = ("H  Compare" if archive else ["H   Clue","H   Explain","H   Hide"][hint])
	actions[1].text = "V   Take over" if demo else "V   Demo"
	actions[2].text = "P  Resume" if paused else ("P  Pause" if demo or archive else "P  Preview")
	actions[5].text = "M   Sound "+("on" if music.enabled else "off")
	actions[4].text = "Enter   Next study" if trial==5 else "Enter   Next room"
	if archive:
		var record = thread.rooms[trial]
		say("name","The Red Thread",CORAL)
		say("room","Original reel    /    "+record.name)
		say("goal","THE ARCHIVE")
		say("law",record.goal)
		say("mode","ORIGINAL REEL    /    "+("Mistake" if wrong else "Solution"))
		say("note",record.reason if wrong else record.tell)
		say("foot","H compares the mistake. T returns to the playable rooms. See 01 in the index for the new playable Red Thread.")
		return
	var slot = context()
	var join = slot==-1
	var index = level.ids[maxi(slot,0)]
	var study = items[index]
	var tell = Book.NOTES[trial-3] if join else level.beds[slot].tell
	var insight = Book.PASSAGES[trial-3] if join else study.secret
	if secret_btn.visible and hint==2:
		insight += " The pin above the start wears wings and brass. J demonstrates why."
	if g.s.eclipse:
		tell = "The rose repeats the hem of the upper leaf. The pink leaves have hollow centres."
		insight = Book.REVEALS[4]
	say("name","%02d    %s"%[id+1,items[id].name],WHITE)
	say("room",Book.TITLES[trial]+"    /    "+level.title)
	say("goal",("FIND THE ROSE" if g.s.eclipse or bonus else "REACH THE FLOWER") if not g.won() else "IN BLOOM")
	say("law","The two gardens meet here. Watch the central span." if join else study.law)
	stage.hint = hint>0
	var status = "PLAY    /    Move at your own pace"
	var message = "Walk to the white flower. Start with WASD. The arrow keys move the moth independently."
	if g.s.turn>0:
		message = tell if join else level.beds[slot].title+"    /    "+study.law if slot==1 else "Walk on stone and open leaves. You can experiment freely. U takes back one action." if id==1 else tell
	if note: message = note
	if last and not demo: status = "PLAY    /    "+DISPLAY[last]+"    "+("Release" if last=="x" and not g.s.sewing else VERB[last])+"     ·     Turn "+str(g.s.turn)
	if hint:
		status = "LOOK CLOSER" if hint==1 else "HOW IT WORKS"
		message = tell if hint==1 else insight
	var footer = "1–6   Rooms       [  ]   Studies       V   Watch from start       N   Step through       T   Original Red Thread"
	if demo:
		var sequence = []
		for k in route().substr(cursor,9): sequence.append(DISPLAY[k])
		status = ("PAUSED" if paused else "DEMO")+"    /    %d of %d     ·     "%[cursor,route().length()]
		if last: status += DISPLAY[last]+"   "+("Release" if last=="x" and not g.s.sewing else VERB[last])
		else: status += "First, look at the room"
		message = tell if cursor==0 or hint==1 else insight
		if bonus: message = Book.REVEALS[[0,1,1,2,2,3,4,4,4,5,5,6,6,6,6][cursor]]
		footer = "Next     "+"   ".join(sequence)+"        /        P pauses    ·    N steps    ·    U rewinds    ·    Play any move to take over"
	elif g.won():
		status = "DEMO COMPLETE    /    R to try it yourself" if assisted else "CROSSING COMPLETE    /    Enter to continue"
		message = insight
		if g.h==g.HIDDEN and g.s.eclipse:
			message = "You found the rose. The same light opens one leaf with its rim and another with its shadow."
		footer = "R   Try again       U   Undo one step       V   Replay       Enter   Continue"
	say("mode",status,GOLD if demo else SEA)
	say("note",message)
	say("foot",footer)

func _process(dt):
	if library.visible: return
	if archive:
		if not paused:
			var start = film
			film = minf(1,film+dt/10.0)
			music.effect("thread",trial,wrong,start,film)
			stage.original(trial,film,wrong,thread)
			if film>=1:
				paused = true
				refresh()
		return
	stage.advance(dt)
	if demo and not paused:
		delay -= dt
		if delay<=0: play_next()
	elif repeat!="":
		hold -= dt
		if hold<=0:
			hold = 0.19
			manual(repeat)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		repeat = ""

func _input(event):
	if not event is InputEventKey or event.echo: return
	var code = event.keycode
	if code not in KEYS and event.physical_keycode in KEYS: code = event.physical_keycode
	if not event.pressed:
		if KEYS.get(code,"")==repeat: repeat = ""
		return
	get_viewport().set_input_as_handled()
	if library.visible:
		look_up(event)
		return
	repeat = ""
	if code in KEYS and not archive:
		manual(KEYS[code])
		if KEYS[code] in "wasdUDLR" and not g.won() and stage.bumped==Vector2.ZERO:
			repeat = KEYS[code]
			hold = 0.4
	elif code>=KEY_1 and code<=KEY_6: choose(code-KEY_1)
	else:
		match code:
			KEY_TAB: show_index()
			KEY_BRACKETLEFT: change(-1)
			KEY_BRACKETRIGHT: change(1)
			KEY_R: retry()
			KEY_U,KEY_BACKSPACE: undo()
			KEY_H: more()
			KEY_V: watch()
			KEY_P: pause_demo()
			KEY_N: one()
			KEY_M: sound()
			KEY_T: toggle_archive()
			KEY_J: secret()
			KEY_ENTER,KEY_KP_ENTER: advance_room()
			KEY_F1,KEY_QUESTION,KEY_SLASH: help_page()
			KEY_ESCAPE:
				if archive: toggle_archive()
				elif demo: watch()
				else:
					hint = 0
					refresh()
