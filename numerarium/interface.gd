@tool
extends Node2D
const Book = preload("res://numbers.gd")
const State = preload("res://catalogue.gd")
const NAVY := Color("10222e")
const DEEP := Color("0b1824")
const SLATE := Color("20394a")
const PAPER := Color("fff3d4")
const AMBER := Color("ffce79")
const BRASS := Color("b18a58")
const TEAL := Color("86e6cf")
const PINK := Color("ff9c86")
const HINT := Color("b9c9cc")
const MOSS := Color("22504e")
var regular := SystemFont.new()
var heavy := SystemFont.new()
var serif := SystemFont.new()
var host
var game:State
var hits := {}
var focus_n := 1
var study := 0
var map_floor := 0
var viewed := "prime"
var entry := ""
var page := 0
var cursor := Vector2.ZERO

func _ready():
	if Engine.is_editor_hint():
		# An isolated, empty collection for the 2D design view.
		setup({
			"game": State.new(true), "pointer": Vector2(-1,-1), "mode": "",
			"player": {"route": {}}, "shower": 0.0, "lift_time": 0.0,
			"award_time": 0.0, "tip": "", "alert_time": 0.0,
			"stacks": {"target_key": "", "target_n": 0, "loose": {}}
		})

func setup(controller):
	host = controller
	game = host.game
	regular.font_names = PackedStringArray(["Segoe UI","DejaVu Sans"])
	heavy.font_names = regular.font_names
	heavy.font_weight = 700
	serif.font_names = PackedStringArray(["Georgia","DejaVu Serif"])
	serif.font_weight = 720

func target(p:Vector2) -> String:
	for id in hits:
		if hits[id].has_point(p): return id
	return ""

func box(x:float,y:float,w:float,h:float,ink:Color,r:=8.0,outline:=Color.TRANSPARENT):
	var shape := StyleBoxFlat.new()
	shape.bg_color = ink
	shape.set_corner_radius_all(roundi(r))
	shape.anti_aliasing = true
	if outline.a>0:
		shape.set_border_width_all(1)
		shape.border_color = outline
	draw_style_box(shape,Rect2(x,y,w,h))

func panel(x:float,y:float,w:float,h:float):
	box(x+2,y+5,w,h,Color("09071845"),15)
	box(x,y,w,h,Color("0c1e2afa"),15,BRASS)
	box(x+5,y+5,w-10,h-10,Color.TRANSPARENT,11,Color("a6815147"))

func txt(x:float,y:float,s:String,sz:int,ink:Color=PAPER,font:Font=heavy,centre:=false,limit:=0.0):
	while limit>0 and sz>11 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>limit: sz -= 1
	if centre: x -= font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x/2
	draw_string(font,Vector2(roundf(x),roundf(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,ink)

func para(x:int,y:int,s:String,w:int,sz:=17,ink:=HINT,lines:=3):
	draw_multiline_string(regular,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,w,sz,lines,ink)

func click(id:String,x:float,y:float,w:float,h:float,s:String,lit:=false,sz:=17):
	var r := Rect2(x,y,w,h)
	hits[id] = r
	var hot := r.has_point(cursor)
	var color := AMBER if lit else (MOSS if hot else SLATE)
	box(x,y,w,h,color,9,PAPER if hot else (BRASS if lit else Color("476371")))
	txt(x+w/2,y+h/2+sz*0.35,s,sz,NAVY if lit else (TEAL if hot else PAPER),heavy,true,w-10)

func gem(p:Vector2,r:float,c:Color):
	var points := PackedVector2Array()
	for j in 8:
		points.append(p+Vector2.from_angle(PI*j/4)*r*(0.39 if j%2 else 1.0))
	draw_colored_polygon(points,c)

func bar(x:float,y:float,w:float,t:float,c:Color=TEAL):
	box(x,y,w,7,SLATE,4)
	if t>0: box(x,y,maxf(7,w*t),7,c,4)

func blocks(p:Vector2) -> bool:
	return p.y>=685 or p.y<=96 or (host.award_time>0 and p.x>=1052 and p.y<=(306 if game.pinned!="" else 258))

func _draw():
	if not host: return
	hits.clear()
	cursor = host.pointer
	match host.mode:
		"lens": inspection()
		"shelf": shelf_view()
		"": in_game()
		"end": ending()
		_: menu()
	if host.shower>0 and host.mode in ["","end"]: confetti()
	if host.lift_time>0:
		var t:float = sin(host.lift_time*PI)
		box(0,0,1440,810,Color(DEEP,t),0)
		txt(720,405,"The Observatory" if host.destination else "The Great Hall",41,Color(AMBER,t),serif,true)

func in_game():
	panel(16,14,370,78)
	txt(39,44,"Observatory" if game.floor_id else "Great Hall",23,PAPER,serif)
	txt(299,43,"%d / %d  filed"%[game.earned,game.required],17,TEAL,heavy,true)
	bar(39,61,321,game.earned/float(game.required))
	panel(409,14,622,78)
	for j in 4:
		var x := 423+149*j
		var r := Rect2(x,26,143,54)
		var hot := r.has_point(cursor)
		var face:bool = j==0 if Engine.is_editor_hint() else host.wall_number()==j
		hits["wall/"+str(j)] = r
		box(x,26,143,54,MOSS if hot or face else SLATE,8,AMBER if face else HINT if hot else Color.TRANSPARENT)
		txt(x+71,49,Book.WALLS[j],18,AMBER if face else PAPER,heavy,true)
		txt(x+71,70,"%d – %d"%[game.floor_id*960+j*240+1,mini(1900,game.floor_id*960+(j+1)*240)],15,TEAL if face else HINT,regular,true)
	panel(1052,14,372,78)
	click("map",1065,29,79,48,"Map")
	click("rules",1150,29,88,48,"Guide")
	click("album",1244,29,85,48,"Album")
	click("pause",1335,29,76,48,"Menu")

	click("zoom_out",16,248,45,41,"−",false,22)
	var zoom_label := "%d%%" % roundi(game.zoom*100.0)
	if not Engine.is_editor_hint() and host.player.framing():
		zoom_label = "Auto"
	click("zoom_reset",66,248,81,41,zoom_label)
	click("zoom_in",152,248,45,41,"+",false,22)
	if game.earned>=250: click("draw",16,296,181,42,"G   Draw one")
	var shown:String = host.stacks.target_key
	if shown!="": viewed = shown
	click("rack/"+viewed,16,200,181,42,"B   View shelves")
	if host.award_time>0 and host.tip=="":
		var y := 202 if game.pinned!="" else 154
		panel(1052,y,372,104)
		txt(1072,y+31,host.award,21,AMBER,serif,false,330)
		para(1072,y+55,host.award_text,330,16,PAPER,3)
	elif game.save_result!=OK:
		txt(720,132,"Save unavailable. Check your user data folder.",19,PINK,heavy,true)
	click("lift",16,104,181,42,"T   Downstairs" if game.floor_id else "T   Upstairs")
	click("face",16,152,181,42,"F   Face stacks")
	click("lamp",1052,104,372,42,"L    "+game.lamp_text(),game.light!="")
	if game.pinned!="": click("send",1052,153,372,42,"E    Send to "+Book.HEAD[game.pinned][0],game.active>0)
	var n := game.number(host.stacks.target_n)
	var k:String = host.stacks.target_key
	var held := game.number(game.active)
	var hover := target(cursor)
	var title := ""
	var sub := ""
	if not host.player.route.is_empty():
		title = host.player.route.label
		sub = "Walking    /    Esc to stop"
	elif hover.begins_with("zoom_"):
		title = "Zoom    ·    " + zoom_label
		sub = "Ctrl + wheel or + / −    •    Click the percentage to reset"
	elif hover == "pause":
		title = "Menu    ·    Esc"
		sub = "Save a visit, load a slot or read the controls"
	elif hover.begins_with("wall/"):
		var i := int(hover.substr(5))
		title = "Walk to the "+Book.WALLS[i].to_lower()+" wall"
		var names := []
		for j in 3: names.append(Book.HEAD[game.rules[game.floor_id*12+i*3+j]][0])
		sub = "    •    ".join(names)
	elif hover.begins_with("drop/"):
		title = "Return "+Book.face(game.number(int(hover.substr(5))))+" to its stack"
		sub = "This copy goes back to its original spot."
	elif hover.begins_with("pick/"):
		n = game.number(int(hover.substr(5)))
		title = "Select %s    /    %s copies filed"%[Book.face(n),game.tally(n)]
		sub = "Right-click for prime factors    •    × to put back"
	elif k!="":
		title = Book.HEAD[k][0]+"    /    "+Book.HEAD[k][1]
		sub = ("Click to read about this family" if game.bag.is_empty() else "Select a number to file here") if held==0 else ("Walk over and file %s" if host.distance_to_point(host.library.cases[k].global_position)>game.throw_range() else "Click to file %s")%Book.face(held)
		if host.stacks.target_value>0:
			title = Book.face(host.stacks.target_value)+"   /   "+Book.HEAD[k][0]
			if held==0: sub = "Right-click to inspect    •    B to see every shelf"
	elif n in host.stacks.loose:
		var count:int = host.stacks.loose[n]
		title = "%s    /    %d left in this stack"%[Book.face(n),count] if count>1 else Book.face(n)+"    /    One copy left"
		sub = "Click to collect    •    Right-click for prime factors" if n<=Book.LIMIT else "Click to collect    •    Right-click to explore"
		if game.earned>=8 and count>1: sub += "    •    Shift-click for stack"
		if game.earned>=150 and game.pinned!="": sub += "    •    Ctrl-click to send"
	elif game.done():
		title = "All 24 families restored"
		sub = "Browse the album to revisit any number"
	elif held>0:
		title = "Choose one cabinet for %s"%Book.face(held)
		sub = "H for a hint    •    R for the field guide    •    Click one cabinet"
	elif not game.bag.is_empty():
		title = "Choose your next number"
		sub = "Click a slot below or scroll to select"
	else:
		title = "Click a number, then a cabinet"
		sub = "WASD to walk    •    Right-drag to look    •    Tab for map"
		if game.earned==0: sub = "Try 4 in Squares   •   WASD to walk   •   Right-drag to look"
	if host.tip!="":
		panel(223,104,809,54)
		txt(556,138,host.tip,18,AMBER,heavy,true,632)
		click("guide",886,112,130,38,"Walk there")
	var ink := TEAL
	if host.alert_time > 0 and not hover.begins_with("drop/") and not hover.begins_with("pick/"):
		var message: PackedStringArray = host.alert.split("    /    ",false,1)
		title = message[0]
		sub = message[1] if message.size()>1 else sub
		ink = PINK if host.alert_bad else TEAL
	tray(held)
	if game.bag.is_empty():
		txt(720,731,title,22,PAPER,heavy,true,550)
		txt(720,762,sub,17,ink,regular,true,550)
	else:
		var width := maxf(heavy.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x,
			regular.get_string_size(sub,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x)
		var w := clampf(width+72,370,920)
		panel(720-w/2,602,w,74)
		txt(720,632,title,22,PAPER,heavy,true,w-32)
		txt(720,659,sub,17,ink,regular,true,w-32)

func tray(held:int):
	panel(16,688,395,107)
	if held:
		txt(40,724,"Selected   %s"%Book.face(held),23,AMBER,serif)
		txt(316,723,game.tally(held)+" copies filed",17,HINT,regular,true)
		click("inspect",34,739,119,40,"I   Explore",false,16)
		click("hint",160,739,103,40,"H   Hint",host.tip!="",16)
		click("return",270,739,122,40,"Put back",false,16)
	else:
		txt(39,724,"%d / 24 families restored"%game.completed(),21,PAPER,serif)
		txt(39,758,"F turns you toward the stacks." if game.bag.is_empty() else "Choose a number in your bag.",17,HINT,regular)
	panel(423,688,594,107)
	var cap := game.capacity()
	for i in (0 if game.bag.is_empty() else cap):
		var x := 720.0+(i-(cap-1)*0.5)*66.0
		if i>=game.bag.size():
			box(x-28,710,56,64,SLATE,7,Color("3c5664"))
			txt(x,748,str(i+1),17,HINT,regular,true)
			continue
		var copy_id:int = game.bag[i]
		var rect := Rect2(x-29,701,58,81)
		var hot := rect.has_point(cursor)
		var active := game.active==copy_id
		var y := 703 if active else 709
		var close := Vector2(x+21,y+6)
		var drop := Rect2(close-Vector2(13,13),Vector2(26,26))
		hits["drop/"+str(copy_id)] = drop
		hits["pick/"+str(copy_id)] = rect
		box(x-29,y,58,71,AMBER if active else (TEAL if hot else PAPER),7,AMBER if active else BRASS)
		box(x-25,y+4,50,63,Color.TRANSPARENT,4,BRASS)
		txt(x,y+21,str(i+1),13,Color("725246"),regular,true)
		txt(x,y+51,Book.face(game.number(copy_id)),27,NAVY,heavy,true,46)
		if active: gem(Vector2(x,y+69),8,PAPER)
		draw_circle(close,12.5,NAVY,true,-1,true)
		draw_circle(close,11,PINK if drop.has_point(cursor) else Color("94413f"),true,-1,true)
		var ink := NAVY if drop.has_point(cursor) else PAPER
		for side in [-1,1]:
			var v := Vector2(4,4*side)
			draw_line(close-v,close+v,ink,2.1,true)
	panel(1029,688,395,107)
	var next := []
	for gift in State.GIFTS:
		if game.earned<gift[0]:
			next = gift
			break
	var s := "All powers unlocked" if next.is_empty() else "%s at %d"%[next[1],next[0]]
	txt(1051,722,s,19,AMBER,heavy,false,344)
	click("gifts",1049,739,134,40,"P   Powers",false,16)
	if game.earned>=5: click("nearest",1191,739,211,40,"Q   Find nearest",false,16)
	else: txt(1200,765,"File copies to unlock",16,HINT,regular)

func confetti():
	var start := 2.4 if game.done() else 1.45
	var t:float = clampf(1-host.shower/start,0,1)
	for i in 88:
		var p := Vector2(720+sin(i*7.81+1)*880*t,482-(0.3+fposmod(i*2.139,1.0))*1800*t+1540*t*t)
		var c:Color = [AMBER,TEAL,PAPER,PINK][i%4]
		c.a = minf(1,host.shower*2)
		gem(p,4+4*absf(sin(i+host.clock*5)),c)
func menu():
	box(0,0,1440,810,Color("060d1bc5"),0)
	panel(67,36,1306,738)
	var choices := [["map","Map"],["rules","Field guide"],["lamp","Lantern"],["album","Album"],["gifts","Powers"],["help","Controls"]]
	for i in choices.size():
		var pair:Array = choices[i]
		click(pair[0],102+i*164,64,152,45,pair[1],host.mode==pair[0],18)
	click("back",1131,64,202,45,"Back to menu" if host.from_menu else "Back to hall",false,18)
	box(103,130,1231,2,Color("3b5360"))
	match host.mode:
		"map": atlas()
		"rules": guide()
		"album": album()
		"gifts": rewards()
		"lamp": lantern()
		"help": manual()

func atlas():
	for f in 2:
		click("map/"+str(f),105+f*272,151,257,44,["1   Great Hall","2   Observatory"][f],map_floor==f)
	txt(699,182,"Walk to a cabinet or pin it as your destination.",20,TEAL)
	var centre := Vector2(365,462)
	box(110,208,510,510,DEEP,14,BRASS)
	for j in 3:
		draw_arc(centre,87+66*j,0,TAU,80,SLATE,1.5,true)
	for j in 4:
		var point := centre+Vector2.UP.rotated(j*PI/2)*231
		txt(point.x,point.y+6,Book.WALLS[j][0],18,AMBER,heavy,true)
	for n in host.stacks.loose:
		if (n-1)/960!=map_floor: continue
		var p:Vector3 = host.stacks.homes[n]
		var xy := centre+Vector2(p.x,p.z)*10.25
		draw_circle(xy,4.7 if n in game.lit else 2.45,TEAL if n in game.lit else BRASS if game.light=="" else SLATE)
		hits["go/"+str(n)] = Rect2(xy-Vector2.ONE*6,Vector2.ONE*12)
		if xy.distance_to(cursor)<5.5:
			txt(365,751,"Walk to "+Book.face(n),17,TEAL,heavy,true)
	if map_floor==game.floor_id:
		var loc := centre+Vector2(host.player.observer.x,host.player.observer.z)*10.25
		var aim := Vector2.UP.rotated(-host.player.yaw)
		draw_circle(loc,9,NAVY)
		draw_colored_polygon(PackedVector2Array([loc+aim*14,loc-aim*7+aim.orthogonal()*7,loc-aim*7-aim.orthogonal()*7]),PAPER)
	for i in 12:
		var key:String = game.rules[map_floor*12+i]
		var y := 210+44*i
		txt(672,y+25,Book.WALLS[i/3] if i%3==0 else "",17,AMBER)
		txt(758,y+25,Book.HEAD[key][0],17,PAPER,heavy,false,211)
		txt(977,y+25,"%d / %d"%[game.count(key),game.rows[key].size()],16,TEAL,regular)
		click("walk/"+key,1074,y,119,36,"Walk here",false,16)
		click("pin/"+key,1204,y,119,36,"Pinned" if key==game.pinned else "Pin",key==game.pinned,16)

func example() -> int:
	return game.rows[game.rules[study]][page]

func guide():
	for f in 2:
		var x := 102+232*f
		txt(x+4,169,["GREAT HALL","OBSERVATORY"][f],16,TEAL)
		for j in 12:
			var i := f*12+j
			click("study/"+str(i),x,188+45*j,221,39,Book.HEAD[game.rules[i]][0],i==study,17)
	var key:String = game.rules[study]
	var data:Array = Book.HEAD[key]
	var n := example()
	var size:int = game.rows[key].size()
	txt(600,180,"%s   /   %s wall"%["Observatory" if study>=12 else "Great Hall",Book.WALLS[(study%12)/3]],18,TEAL)
	txt(600,234,data[0],38,AMBER,serif)
	txt(603,274,data[1],21,PAPER)
	para(603,309,data[2],701,20,HINT)
	box(599,382,720,235,DEEP,13,BRASS)
	var is_symbol := n>Book.LIMIT
	txt(959,417,"Example %d of %d"%[page+1,size],16,TEAL,heavy,true)
	txt(959,483,Book.face(n),55,PAPER,serif,true)
	txt(959,521,Book.explain(key,n),21,AMBER,heavy,true,686)
	click("prev",619,432,66,50,"‹",false,28)
	click("next",1232,432,66,50,"›",false,28)
	if not is_symbol:
		click("example",818,550,274,45,"Explore with beads")
	else: txt(959,578,"Look for the symbols in the west aisle upstairs.",17,HINT,regular,true)
	if game.earned:
		click("shine",601,646,357,54,"Light up this family",true)
	else:
		txt(601,677,"File one copy to unlock light.",18,HINT)
	click("walk/"+key,972,646,167,54,"Walk here")
	click("rack/"+key,1150,646,168,54,"View shelves")
	txt(601,732,"Turn the pages to see every example in this collection.",17,HINT,regular)

func album():
	var start := (focus_n-1)/100*100
	click("pageback",106,154,60,44,"‹",false,26)
	click("pageforward",646,154,60,44,"›",false,26)
	txt(406,184,"Album    /    %d – %d"%[start+1,mini(game.stock.size(),start+100)],23,PAPER,serif,true)
	for j in 100:
		var n := start+j+1
		if n>game.stock.size(): break
		var x := 106+j%10*60
		var y := 216+j/10*52
		var r := Rect2(x,y,55,47)
		var focus := n==focus_n
		var done := game.missing(n).is_empty()
		var color := AMBER if focus else (MOSS if done else SLATE)
		box(x,y,55,47,color,6,TEAL if r.has_point(cursor) or done else BRASS if n in game.lit else Color.TRANSPARENT)
		hits["tile/"+str(n)] = r
		txt(x+27,y+30,Book.face(n),18,NAVY if focus else PAPER,heavy,true,49)
	txt(755,183,"Type a number to jump    /    "+entry,19,TEAL)
	txt(757,258,Book.face(focus_n),55,AMBER,serif)
	txt(915,250,game.tally(focus_n)+" copies filed",22,PAPER)
	var n := focus_n
	txt(757,300,"%s   /   %s aisle"%["Observatory" if n>960 else "Great Hall",Book.WALLS[((n-1)%960)/240]],19,HINT)
	var record := []
	for k in game.rules:
		if n in game.marks[k]: record.append(Book.HEAD[k][0])
	para(757,346,"Filed in   "+"  •  ".join(record) if record else "No copies filed yet.",535,19,PAPER,5)
	var story := Book.story(n)
	if story!="":
		txt(757,510,"A CLOSER LOOK",16,TEAL)
		para(757,546,story,541,21,PAPER)
	click("inspect",755,644,239,54,"Explore",false,19)
	if not game.missing(n).is_empty():
		click("locate",1010,644,287,54,"Find stack" if n in host.stacks.loose else "Select from bag",true,19)
	txt(755,736,"Green squares mark fully collected numbers.",17,HINT,regular)

func lantern():
	txt(118,190,"Number lantern",32,AMBER,serif)
	txt(118,228,"Choose a glow. Q can then lead you to the nearest matching stack.",19,HINT)
	if game.earned<1:
		txt(118,306,"File one copy to light the lantern. Try 4 in Squares on the north wall.",22,TEAL)
		if game.pinned!="": click("clear",118,350,330,51,"Clear pin")
		return
	var operand := clampi(int(entry) if entry!="" else game.operand,1,Book.LIMIT)
	txt(119,300,"Type a number between 1 and 1900",19,PAPER)
	box(119,321,412,97,DEEP,12,BRASS)
	txt(325,386,str(operand),44,AMBER,serif,true)
	txt(120,455,"Backspace to edit",17,HINT)
	click("lamp/multiple",119,490,412,51,"Multiples of "+str(operand))
	click("lamp/divisor",119,551,412,51,"Divisors of "+str(operand))
	if operand<=10: click("lamp/factors",119,612,412,51,"%d prime factors (count repeats)"%operand)
	txt(617,298,"Glow by family",26,AMBER,serif)
	para(618,339,"Pick a family in the guide and choose Light up this family. Its loose numbers will shine until you have filed them there.",629,20,HINT)
	click("choose_family",616,430,330,51,"Choose a family",true)
	txt(617,539,"Current light    /    "+game.lamp_text(),19,TEAL)
	txt(617,576,"Pinned    /    "+(Book.HEAD[game.pinned][0] if game.pinned!="" else "None"),19,PAPER)
	click("clear",616,611,330,51,"Clear glow and pin")
	txt(118,730,"The light only helps you find numbers. You choose where to file each copy.",18,HINT,regular)

func rewards():
	txt(118,181,"Powers",31,AMBER,serif)
	txt(390,181,"%d copies filed. Powers stay with you on both floors."%game.earned,19,TEAL)
	for i in State.GIFTS.size():
		var gift:Array = State.GIFTS[i]
		var y := 210+i*44
		if i%2==0: box(107,y,1222,42,DEEP,6)
		var earned:bool = game.earned>=gift[0]
		txt(126,y+28,"Ready" if earned else str(gift[0]),17,TEAL if earned else HINT)
		txt(240,y+28,gift[1],18,AMBER if earned else PAPER)
		txt(503,y+28,gift[2],18,HINT,regular,false,800)

func manual():
	txt(117,185,"A place for every copy",31,AMBER,serif)
	var lines := [
		["Collect","Click a number. The top copy goes into your bag. Click a cabinet to file that copy."],
		["Stacks","Each copy needs a different cabinet. A failed guess leaves everything in your bag."],
		["Select","Click a slot, scroll or press 1–8. Click × on any carried copy to put it back."],
		["Move","WASD to walk. Shift to run. Right-drag to look. Ctrl + wheel to zoom. 0 resets zoom."],
		["Navigate","T changes floors. Tab opens the map. F turns you toward the stacks."],
		["Learn","R opens the guide. Right-click a number for prime factors. C opens the album. H gives a hint."],
		["Find","L opens the lantern. P lists powers and their shortcuts. Q finds the nearest lit stack."],
		["Deliver","Pin a cabinet on the map. Press E to send your selection. Esc cancels a walk."],
		["Progress","Both floors save together. The clock gains one light for each full cabinet on this floor."]
	]
	for j in lines.size():
		var y := 238+47*j
		txt(119,y,lines[j][0],18,TEAL)
		txt(301,y,lines[j][1],18,PAPER,regular,false,992)
	click("quiet",119,674,195,49,"Sound off" if game.muted else "Sound on")
	txt(379,705,"Look speed   %.2f"%game.sensitivity,18)
	click("slow",564,674,52,47,"−")
	click("fast",625,674,52,47,"+")
	txt(769,704,"F11    Full screen",18)

func ending():
	panel(310,213,820,387)
	txt(720,293,"The two clocks shine",41,AMBER,serif,true)
	txt(720,365,"3,000 copies   •   1,906 values   •   24 full cabinets",25,TEAL,heavy,true)
	txt(720,427,"The entire collection is yours to explore.",20,PAPER,regular,true)
	click("album",463,492,244,56,"Open the album",true)
	click("back",726,492,244,56,"Keep exploring")

func inspection():
	var l = host.lens
	txt(68,65,"THE COUNTING TABLE",17,TEAL)
	txt(68,110,str(l.number),35,PAPER,serif)
	click("back",1183,52,191,51,"Esc   Return")
	var factors := Book.factors(l.number)
	var desc := "PRIME FACTORS   ·   %d including repeats"%factors.size()
	var equation := "%d = %s"%[l.number," × ".join(factors)]
	if factors.is_empty():
		desc = "PRIME FACTORS"
		equation = "1 has no prime factors"
	elif factors.size()==1:
		desc = "ONE PRIME FACTOR"
		equation = "%d is prime"%l.number
	txt(720,35,desc,17,TEAL,heavy,true)
	txt(720,78,equation,34,AMBER,heavy,true,860)
	txt(720,115,l.equation,21,PAPER,serif,true,811)
	txt(720,146,l.summary,18,HINT,regular,true,1045)
	txt(720,626,"Drag to turn the beads    /    Scroll for columns    /    Coral marks the remainder",17,HINT,regular,true)
	var tools := ["groups","square","triangle","cube"]
	for j in 4:
		click(tools[j],276+226*j,656,209,52,str(j+1)+"    "+tools[j].capitalize(),l.kind==tools[j],19)
	if l.kind=="groups":
		click("narrow",511,728,56,40,"−")
		txt(720,755,"%d columns"%l.cols,20,TEAL,heavy,true)
		click("wider",874,728,56,40,"+")
	else: txt(720,761,"Press 1 to try dividing into equal groups",18,TEAL,regular,true)

# Same bottom-up coordinates as the physical case. Even the widest
# family fits at a readable scale without hiding earlier entries.
func shelf_view():
	var rack = host.library.cases[viewed]
	var high:int = rack.highest
	var highest := Book.face(rack.order[high]) if high>=0 else "—"
	box(0,0,1440,810,Color("060d1bcc"),0)
	panel(39,26,1362,756)
	txt(84,91,Book.HEAD[viewed][0],32,AMBER,serif,false,346)
	txt(455,70,"%d / %d filed"%[game.count(viewed),rack.order.size()],19,TEAL)
	txt(455,101,"Highest    "+highest,19,PAPER)
	click("earlier",771,56,112,46,"‹   Prev")
	click("later",893,56,112,46,"Next   ›")
	click("about",1015,56,145,46,"Field guide")
	click("back",1170,56,183,46,"Back to hall")
	box(77,129,1286,550,DEEP,9,BRASS)
	var lines:int = rack.rows.size()
	if lines==0:
		txt(720,394,"Ready for the first number",29,PAPER,serif,true)
		txt(720,436,"A new high opens the shelves below it.",19,HINT,regular,true)
	else:
		var w := minf(126,1256.0/rack.cols)
		var dy := minf(81.0,522.0/lines)
		var start:float = 720.0-rack.cols*w*0.5
		var bottom := 404.0+lines*dy*0.5
		for row in lines:
			var y := bottom-dy*(row+1)
			box(start-2,y+dy-2,w*rack.cols+4,2,BRASS,0)
			for j in int(rack.cols):
				var rank:int = row*rack.cols+j
				if rank>=rack.order.size(): break
				var n:int = rack.order[rank]
				var x:float = start+j*w
				var found:bool = n in game.marks[viewed]
				var rect := Rect2(x+2,y+1,w-4,dy-4)
				var hot := rect.has_point(cursor)
				var ink := Color("172e3b")
				if found:
					ink = MOSS if rank!=high else AMBER
					hits["read/"+str(n)] = rect
				box(rect.position.x,rect.position.y,rect.size.x,rect.size.y,ink,3,PAPER if hot and found else Color.TRANSPARENT)
				if found:
					var size := mini(28,floori(dy*0.71))
					txt(x+w/2,y+dy/2+size*0.31-1,Book.face(n),size,NAVY if rank==high else PAPER,heavy,true,w-8)
				else:
					draw_circle(rect.get_center(),1.7,Color("496675"))
	txt(720,734,"Read left to right from the bottom. Dots are unfilled spaces. Click a number to inspect it.",18,HINT,regular,true)
