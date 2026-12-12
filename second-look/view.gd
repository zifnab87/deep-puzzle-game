extends Control

const Rules = preload("res://exhibits.gd")
const GOLD = Color("f6ce86")
const CREAM = Color("fff7e6")
const MUTED = Color("b4c3cd")
const MINT = Color("7df0d2")
const DARK = Color("101321")
var g
var page := 0
var regular := SystemFont.new()
var heavy := SystemFont.new()
var display := SystemFont.new()
var buttons := {}
var veil := GradientTexture2D.new()

func _ready():
	regular.font_names = PackedStringArray(["Segoe UI","DejaVu Sans"])
	heavy.font_names = regular.font_names
	heavy.font_weight = 650
	display.font_names = PackedStringArray(["Georgia","DejaVu Serif"])
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color("080d18ff"),Color("080d18ea"),Color("080d1800")])
	ramp.offsets = PackedFloat32Array([0,0.52,1])
	veil.gradient = ramp
	veil.fill_from = Vector2(0,0)
	veil.fill_to = Vector2(0,1)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func at(p:Vector2) -> String:
	for name in buttons:
		if buttons[name].has_point(p): return name
	return ""

func pen(x:float,y:float,s:String,sz:int,c:Color=CREAM,font:Font=regular,centre:=false):
	if centre: x -= font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*0.5
	if font==heavy and sz>=18:
		draw_string(font,Vector2(roundf(x)+1,roundf(y)+1),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color("00000093"))
	draw_string(font,Vector2(roundf(x),roundf(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)

func fit(x:int,y:int,s:String,sz:int,w:float,c:Color,font:Font):
	while sz>13 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w: sz -= 1
	pen(x,y,s,sz,c,font)

func panel(rect:Rect2,bg:Color,edge:Color,radius:=7):
	var b := StyleBoxFlat.new()
	b.set_corner_radius_all(radius)
	b.set_border_width_all(1)
	b.border_color = edge
	b.bg_color = bg
	draw_style_box(b,rect)

func button(id:String,x:float,y:float,w:float,title:String,bright:=false):
	var r := Rect2(x,y,w,42)
	buttons[id] = r
	var on:bool = r.has_point(g.pointer) or (id=="compare" and g.props.compare)
	panel(r,(CREAM if on else GOLD) if bright else (Color("2d4650") if on else Color("101924ec")),GOLD if bright or on else Color("657079"))
	pen(x+w/2,y+27,title,16,DARK if bright else CREAM,heavy,true)

func eye(x:float,y:float):
	var centre := Vector2(x,y)
	for sign_y in [-1,1]:
		var points := PackedVector2Array()
		for j in 25:
			points.append(centre+Vector2(j-12,sign_y*6.6*sin(j*PI/24)))
		draw_polyline(points,GOLD,1.5,true)
	draw_circle(centre,3.8,GOLD)

func _draw():
	if not g.game: return
	buttons.clear()
	var i:int = g.game.index
	var room:Array = g.game.words()
	if g.book:
		journal()
		return
	if g.leaving<=0:
		draw_texture_rect(veil,Rect2(0,0,1280,184),false)
		eye(50,34)
		pen(74,39,"S E C O N D   L O O K      /      ROOM   %02d    OF    28"%(i+1),14,GOLD,heavy)
		pen(36,83,room[0],38,CREAM,display)
		if not g.game.solved: fit(38,118,room[1],20,1195,CREAM,heavy)
		button("mute",1042,26,101,"Sound off" if g.music.muted else "Sound on")
		button("book",1154,26,90,"Rooms")
		if g.game.solved:
			discovery(room,i)
		else:
			draw_set_transform(Vector2(1280,720),PI)
			draw_texture_rect(veil,Rect2(0,0,1280,174),false)
			draw_set_transform(Vector2.ZERO)
			var stat:String = g.game.status()
			if g.hint: stat = room[3]
			fit(37,625,stat,18,888,MINT if g.hint or g.game.feedback!="" else GOLD,heavy)
			fit(37,658,room[2],18,878,CREAM,regular)
			pen(37,692,"Right drag to look around     ·     Scroll to zoom     ·     Z undo     ·     R reset     ·     H hint",14,MUTED)
			button("hint",1150,631,94,"Hide hint" if g.hint else "Hint")
			button("reset",1044,631,94,"Reset")
			if g.game.history.size()>0: button("undo",938,631,94,"Undo")
			if i==5: button("compare",1090,569,154,"Hold to inspect")
			if g.hover_text!="" and g.drag<0:
				var p:Vector2 = g.pointer+Vector2(0,39)
				var w := heavy.get_string_size(g.hover_text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+30
				p.x = clampf(p.x,w*0.5+5,1275-w*0.5)
				var y := minf(562,p.y)
				panel(Rect2(p.x-w*0.5,y-21,w,32),Color("101924f7"),Color("796544"))
				pen(p.x,y+1,g.hover_text,15,GOLD,heavy,true)
	if g.arrival>0.43 or g.leaving>1.0:
		var opacity := maxf(smoothstep(0.43,0.84,g.arrival),smoothstep(1.0,1.49,g.leaving))
		draw_rect(Rect2(0,0,1280,720),Color(DARK,opacity))

func discovery(room:Array,i:int):
	panel(Rect2(24,544,1232,154),Color("0c1421fc"),Color("9d845a"),13)
	pen(50,576,"DISCOVERY    /    %02d         ·         HOLD  C  OR  THE  BUTTON  TO  COMPARE"%(i+1),14,MINT,heavy)
	pen(49,612,room[4],29,GOLD,display)
	draw_multiline_string(regular,Vector2(50,646),room[5],HORIZONTAL_ALIGNMENT_LEFT,831,18,3,CREAM)
	var action_name:String = "First look"
	if i<8: action_name = ["Show all five","Cover the join","First price","Hide planets","First menu","Relight lamps","Show fronts","Return samples"][i]
	button("compare",910,568,157,action_name)
	button("reset",1079,568,148,"Play again")
	button("next",910,629,317,"Finish tour    →" if i==Rules.COUNT-1 else "Enter next room    →",true)

func journal():
	draw_rect(Rect2(0,0,1280,720),Color("080e19f5"))
	eye(161,82)
	pen(185,87,"S E C O N D   L O O K     /     %d   OF   28   DISCOVERED"%g.cleared,15,GOLD,heavy)
	if g.review>=0 and g.notes.has(g.review):
		var entry:Array = Rules.listing(g.review)
		pen(145,164,entry[0]+"     /     First visit",22,MUTED,heavy)
		pen(142,241,entry[1],44,GOLD,display)
		draw_multiline_string(regular,Vector2(146,311),g.notes[g.review],HORIZONTAL_ALIGNMENT_LEFT,946,26,6,CREAM)
		pen(146,509,"Your first discovery stays here even when you replay the room.",18,MUTED)
		button("book",146,567,206,"← Back to rooms")
		button("room%d"%g.review,889,567,209,"Play again",true)
		return
	pen(144,144,"The gallery is yours" if g.credits else "The gallery",44,CREAM,display)
	pen(146,181,"Select a room to explore it. Notes show what you discovered on your first visit.",18,MUTED)
	for j in 7:
		var i := j+page*7
		var r := Rect2(147+(j%2)*500,220+floori(j/2.0)*98,482,84)
		var on:bool = i<=g.cleared
		if g.notes.has(i):
			buttons["notes%d"%i] = Rect2(r.position+Vector2(385,14),Vector2(90,56))
		if on: buttons["room%d"%i] = r
		var hot:bool = on and r.has_point(g.pointer)
		panel(r,Color("22434a") if hot else Color("131f2e"),GOLD if hot else Color("344351"))
		if g.notes.has(i):
			var q:Vector2 = r.position+Vector2(389,22)
			panel(Rect2(q,Vector2(80,40)),Color("0c1726"),GOLD if at(g.pointer)=="notes%d"%i else Color("476366"))
			pen(q.x+40,q.y+26,"Notes",16,GOLD,heavy,true)
		pen(r.position.x+22,r.position.y+50,"%02d"%(i+1),23,GOLD if on else MUTED,display)
		pen(r.position.x+78,r.position.y+34,Rules.listing(i)[0] if on else "Locked",21,CREAM if on else MUTED,heavy)
		var detail:String = Rules.listing(i)[1] if i<g.cleared else ("Explore" if on else "Finish the previous room")
		fit(r.position.x+78,r.position.y+61,detail,16,302,MINT if i<g.cleared else MUTED,regular)
	pen(886,541,"Floor %d of 4"%(page+1),17,GOLD,heavy,true)
	if page>0: button("prev",691,542,121,"← Previous")
	if page<3: button("more",960,542,121,"Next →")
	button("book",966,637,162,"Back to room",true)
	pen(147,665,"Tab   Rooms        M   Sound        F11   Fullscreen        Esc   Back",16,MUTED)
