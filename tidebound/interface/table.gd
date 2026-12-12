extends "res://interface/press.gd"

signal command(action: String, index: int)

var g
var picks = []
var steer = false
var view = ""
var muted = false
var choice = -1
var host = -1
var focus = 0
const Field = preload("res://stage/duel.gd")
var before = []
var rolling = {}
var age = 0.0
var report = {}
var report_time = 0.0

func _process(dt):
	if g == null:
		return
	pointer = get_local_mouse_position()
	age += dt
	report_time = maxf(report_time - dt, 0)
	var hand_cursor = false
	for hit in targets:
		if hit[0].has_point(pointer):
			hand_cursor = true
			break
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hand_cursor else Input.CURSOR_ARROW)
	queue_redraw()

func hit_card(i):
	return Rect2(Field.hand_center(i)-Vector2(94,132),Vector2(188,251)).has_point(pointer)

func _unhandled_input(event):
	if g == null or not rolling.is_empty():
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			command.emit("back",-1)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			var p = get_local_mouse_position()
			for hit in targets:
				if hit[0].has_point(p):
					command.emit(hit[1],hit[2])
					return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9:
				command.emit("pick",event.keycode - KEY_1)
			KEY_ESCAPE: command.emit("back",-1)
			KEY_ENTER, KEY_SPACE: command.emit("go",-1)
			KEY_X: command.emit("swap",-1)
			KEY_A,KEY_LEFT: command.emit("aim",posmod(g.aim-1,3))
			KEY_D,KEY_RIGHT: command.emit("aim",(g.aim+1)%3)
			KEY_S: command.emit("steer",-1)
			KEY_M: command.emit("mute",-1)
			KEY_TAB: command.emit("deck",-1)
			KEY_G: command.emit("graft",-1)

func _draw():
	targets.clear()
	if g == null:
		return
	if view == "deck" or view == "graft":
		manifest()
	elif not rolling.is_empty() or g.phase == "battle":
		battle()
	elif g.phase == "salvage":
		draft()
	else:
		ending()

func plaque(box):
	draw_rect(box,Color("031217e9"))
	draw_rect(box,Color("ac8756"),false,1)
	for x in [box.position.x,box.end.x]:
		for y in [box.position.y,box.end.y]:
			diamond(x,y,3,GOLD)

func battle():
	var moving = not rolling.is_empty()
	var aim = rolling.aim if moving else g.aim
	var foe = rolling.target if moving else g.threat(aim)
	var total = g.intent() if not moving else rolling.incoming + (foe.attack if rolling.broken else 0)
	plaque(Rect2(24,22,297,138))
	ornament(48,47,14,GOLD)
	write(70,52,"DUEL   " + ["I","II","III"][g.stage] + " / III     •     " + g.FORMS[g.stage],14,GOLD,label_font)
	write(42,91,g.FOES[g.stage],32,MILK,title_font)
	write(43,117,"HEALTH",13,BONE,label_font)
	write(240,118,"%d / %d" % [g.life,g.LIFE[g.stage]],17,MILK,label_font)
	draw_rect(Rect2(43,131,259,10),Color("622521"))
	draw_rect(Rect2(43,131,259.0*g.life/g.LIFE[g.stage],10),Color("fa5635"))
	button(Rect2(981,22,152,36),"Deck  ·  Tab","deck")
	button(Rect2(1148,22,108,36),"Muted" if muted else "Sound","mute")
	plaque(Rect2(24,219,297,151))
	write(41,249,"%d incoming" % total,23,RED,title_font)
	write(223,247,"Turn %d" % (g.turn if moving else g.turn+1),15,BONE,label_font)
	write(41,281,"Aim   /   " + foe.name,18,GOLD,label_font)
	write(41,309,"Hit for %d to stop %d damage." % [foe.threshold,foe.attack],17,MILK,body_font,264)
	var note = "Click an enemy card to aim."
	if foe.bonus:
		note = "Break it for 3 extra damage."
	write(41,338,note,16,LIGHT,body_font,265)
	var rule = ["","4 armor unless you echo","Echoes fire twice"][g.stage]
	if g.wake.is_empty() and g.stage == 1:
		rule = ""
	if g.rot:
		rule += "  •  %d rot" % g.rot
	if rule:
		draw_rect(Rect2(24,168,297,35),Color("031217e9"))
		center(29,191,287,rule,16,LIGHT,label_font)
	for i in 3:
		var mid = Field.enemy_center(i)
		target(Rect2(mid-Vector2(75,97),Vector2(150,185)),"aim",i)
		if aim == i and not moving:
			var o = mid+Vector2(0,-110+sin(age*4)*3)
			draw_colored_polygon(PackedVector2Array([o+Vector2(-13,-12),o+Vector2(13,-12),o+Vector2(0,4)]),GOLD)
	for i in 5:
		target(Rect2(Field.hand_center(i)-Vector2(94,124),Vector2(188,234)),"pick",i)
	if moving:
		var text = C.NAMES[rolling.wake.id]+" sinks"
		if age > 0.21:
			text = C.NAMES[rolling.rise]+" rises"
		if age > 0.45:
			text = ("Broken!   " if rolling.broken else "") + "%d hit" % rolling.damage
		if age > 0.8:
			text = "%d blocked    •    %d taken" % [mini(rolling.guard,rolling.incoming),rolling.injury] if rolling.life > 0 else "Defeated"
		plaque(Rect2(954,251,302,70))
		center(964,294,282,text,24,GOLD,title_font)
	elif picks.size() == 2:
		plaque(Rect2(954,164,302,209))
		write(970,192,"IF IT RISES",15,GOLD,label_font)
		button(Rect2(1129,173,110,30),"Swap  ·  X","swap")
		for i in 2:
			var up = g.hand[picks[i]]
			var o = g.predict(up,g.hand[picks[1-i]])
			var y = 230 + i*79
			write(970,y,odds_for(i),18,GOLD,label_font)
			write(1032,y,C.NAMES[up.id],19,MILK,title_font,125)
			if o.echo:
				write(1181,y,"ECHO",14,LIGHT,label_font)
			var delta_text = "%+d hull" % o.change
			if o.hull == 0:
				delta_text = "Wreck"
			elif o.life == 0:
				delta_text = "Victory"
			write(970,y+25,"%d hit    %d guard" % [o.damage,o.guard],17,PAPER,label_font)
			write(1164,y+25,delta_text,17,RED if o.change < 0 else LIGHT,label_font)
			write(970,y+44,"Breaks " + foe.name if o.broken else "All three attack",14,LIGHT if o.broken else RED)
	else:
		plaque(Rect2(954,210,302,160))
		write(971,244,"Pick two cards" if picks.is_empty() else "Pick a partner",25,MILK,title_font)
		write(971,275,"Every hit hurts " + g.FOES[g.stage] + ".",17,PAPER,body_font,275)
		write(971,301,"The first card is 65% likely to rise.",16,PAPER,body_font,270)
		write(971,327,"The other sinks first to help it.",16,PAPER)
		write(971,350,"Unbroken cards strike back.",15,RED,label_font)
	if report_time > 0 and not moving:
		var note_text = "%d hit   /   %+d hull" % [report.damage,report.change]
		if report.perfect:
			note_text += "  /  Helm ready"
		plaque(Rect2(954,123,302,45))
		center(961,152,288,note_text,17,GOLD,label_font)
	foot()

func odds_for(i):
	if steer:
		return "100%" if i == 0 else "0%"
	return str(g.ODDS if i == 0 else 100-g.ODDS) + "%"

func foot():
	draw_rect(Rect2(0,642,1280,78),Color('031217f7'))
	line(42,642,1238,642,Color("9e8051"))
	write(49,668,"HULL",15,LIGHT,label_font)
	write(112,670,"%d / %d" % [g.hull,g.MAX_HULL],21,MILK,title_font)
	for i in g.MAX_HULL:
		var tint = (RED if g.hull <= 7 else LIGHT) if i < g.hull else Color("284549")
		draw_rect(Rect2(50 + i * 8,681,6,12),tint)
	line(278,655,278,700,Color("667269"))
	if g.wake.is_empty():
		write(309,670,"Calm water",19,PAPER,title_font)
		write(309,695,"Your first sunken card will leave a wake.",16,BONE)
	else:
		var ink = C.INK[g.wake.id]
		suit(320,665,ink,BRIGHT[ink])
		write(342,671,C.SUITS[ink] + " wake    •    " + C.describe(g.wake,true),19,BRIGHT[ink],label_font,436)
		write(309,695,"Raise a matching suit to repeat this Sink.",16,PAPER)
	var can_cast = picks.size() == 2 and rolling.is_empty()
	button(Rect2(802,653,185,48),"Steering  ·  S" if steer else ("Steer  ·  S" if g.helm else "Helm spent"),"steer",steer,can_cast and g.helm)
	button(Rect2(1007,653,219,48),"Cast the pair  ·  Space","go",true,can_cast)
	if Rect2(802,653,185,48).has_point(pointer):
		draw_rect(Rect2(635,585,573,45),NIGHT)
		center(643,614,558,"Guarantee the first Rise. Match incoming guard exactly to recharge.",16,PAPER,label_font)

func draft():
	draw_rect(Rect2(0,0,1280,720),Color("031116cc"))
	center(0,55,1280,"P A S S A G E   " + ["I","II"][g.stage] + "   C L E A R     /     +5 HULL AT PORT",15,GOLD,label_font)
	center(0,118,1280,"Salvage the wreck",45,MILK,title_font)
	center(0,157,1280,"Take one card whole, or graft its Sink onto a card you own.",20,PAPER)
	for i in 3:
		var pos = Vector2(286 + 248*i,223 - (13 if i == choice else 0))
		var box = Rect2(pos,CARD_SIZE)
		card(pos,C.make(g.prizes[i]),i+1,box.has_point(pointer),"SALVAGE" if i == choice else "")
		target(box,"pick",i)
	if choice >= 0:
		center(99,535,1082,C.notes(C.make(g.prizes[choice])),18,PAPER)
	button(Rect2(381,577,240,54),"Take card  ·  Enter","go",true,choice >= 0)
	button(Rect2(655,577,240,54),"Graft Sink  ·  G","graft",false,choice >= 0)
	button(Rect2(24,22,138,36),"Deck  ·  Tab","deck")

func manifest():
	var grafting = view == "graft"
	draw_rect(Rect2(0,0,1280,720),Color("031116f1"))
	write(57,78,"Graft a second Sink" if grafting else "The ship’s manifest",38,MILK,title_font)
	button(Rect2(1067,38,155,41),"Back  ·  Esc","back")
	var idx = host if grafting else focus
	for i in g.deck.size():
		var item = g.deck[i]
		var row = Rect2(55,115 + i*54,506,46)
		var locked = grafting and item.graft >= 0
		var chosen = i == idx
		draw_rect(row,Color("214345") if chosen else (DEEP if row.has_point(pointer) else NIGHT))
		if chosen:
			draw_rect(row,GOLD,false)
		suit(77,row.position.y+23,C.INK[item.id],BRIGHT[C.INK[item.id]])
		write(104,row.position.y+30,str(i+1) + "   " + C.NAMES[item.id],18,PAPER,label_font)
		var place = "Hand" if g.hand.has(item) else ("Draw" if g.draw_pile.has(item) else "Discard")
		if g.phase != "battle":
			place = "Aboard"
		if item.graft >= 0:
			place = "Grafted" if locked else place + "  +  " + C.NAMES[item.graft]
		write(281,row.position.y+29,place,16,LIGHT,body_font,155)
		write(445,row.position.y+29,"%d sunk" % item.depth,16,BONE)
		if not locked:
			target(row,"pick",i)
	if grafting:
		var prize = g.prizes[choice]
		write(624,153,"From " + C.NAMES[prize],30,GOLD,title_font)
		write(625,196,"Add its Sink to an existing card. Both effects",20,PAPER)
		write(625,226,"fire when that card sinks or echoes.",20,PAPER)
		write(625,260,"The donor is consumed. One graft per card.",18,LIGHT)
		var shown = C.make(prize) if idx < 0 else g.deck[idx].duplicate()
		if idx >= 0:
			shown.graft = prize
		card(Vector2(626,305),shown,0,false)
		write(882,394,"Select a host" if idx < 0 else "After grafting",25,MILK,title_font)
		write(882,433,"Keeps its suit and sink count.",17,PAPER)
		button(Rect2(882,490,263,55),"Graft & sail  ·  Enter","go",true,idx >= 0)
	else:
		var c = g.deck[focus]
		card(Vector2(617,122),c,0,false)
		write(866,153,C.SUITS[C.INK[c.id]] + "   /   " + C.NAMES[c.id],24,GOLD,title_font)
		draw_multiline_string(body_font,Vector2(867,194),C.notes(c),HORIZONTAL_ALIGNMENT_LEFT,328,18,-1,PAPER)
		write(619,443,"Reading the tide",26,MILK,title_font)
		var rules = ["1–5   Pick two. X swaps their odds. Space casts.",
			"Sink resolves before Rise. A matching Rise echoes the last Sink.",
			"Guard lasts one turn. A finishing hit cancels the foe’s attack.",
			"S   Steer guarantees the first Rise. Exact guard resets the helm.",
			"Rot deals damage every turn. Both played cards normally discard.",
			"A / D or click to aim. Break a card to cancel its attack. M mutes."]
		for i in rules.size():
			write(620,479+i*30,rules[i],17,PAPER,body_font,600)

func ending():
	draw_rect(Rect2(0,0,1280,720),Color("031116ac"))
	var won = g.phase == "won"
	center(0,189,1280,"T I D E B O U N D",20,GOLD,label_font)
	center(0,287,1280,"The sea falls silent" if won else "Taken by the tide",59,MILK,title_font)
	center(0,347,1280,"All three passages cleared." if won else "Lost to " + g.FOES[g.stage] + ".",24,PAPER)
	center(0,415,1280,"%d casts      /      %d echoes      /      %d best hit" % [g.casts,g.echoes,g.peak],20,LIGHT,label_font)
	button(Rect2(495,495,290,59),"New voyage  ·  Enter","go",true)
