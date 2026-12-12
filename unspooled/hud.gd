extends "res://islands.gd"
var overlay := ""
var focus_room := 0
var muted := false
var beaten := []
var petals := []
var tip_time := 0.0
var tip := ""
var hint_on := false
var hint_id := ""
var hint_text := ""
var hint_to := -1
var pointer := Vector2(-1,-1)
var buttons := {}

func unlocked(id:int) -> bool:
	if id==World.MAIN: return World.MAIN-1 in beaten and petals.size()>=6
	return id>=0 and id<World.MAIN and (id==0 or id-1 in beaten or id in beaten)

func target() -> String:
	for id in buttons:
		if buttons[id].has_point(pointer): return id
	return ""

func button(id:String,x:float,y:float,w:float,title:String,bright:=false):
	var bounds := Rect2(x,y,w,34)
	buttons[id] = bounds
	var hot := bounds.has_point(pointer) and (overlay=="" or id in ["back","menu","sound","again"])
	plate(x,y,w,34,Color("3c4651") if hot else DEEP,GOLD if hot or bright else Color("41596c"))
	text(x+w/2,y+23,title,16,GOLD if bright or hot else PALE,true,heavy,w-10)

func marker(i:int) -> Color:
	if i in room.moths and not h.bits & (1<<room.moths.find(i)): return GOLD
	if i==room.petal and not h.petal: return PETAL
	if i in room.wheels: return ROSE
	if i==room.arch: return PALE
	if i in room.roots: return LEAF
	if i in room.silk: return AQUA
	if i in room.stone: return JADE
	return Color("435167")

func mappos(i:int,origin:Vector2,width:float) -> Vector2:
	var v:Vector2i = room.coords[i]
	return origin+Vector2(v.x,room.n-1-v.y)*width/float(room.n-1)

# Hover either the route or the grove to see the same island in both.
func hovered_id() -> int:
	if overlay in ["menu","ending"] or h.morph>0: return -1
	var big := overlay=="map"
	var bar := Rect2(118,585,1044,55) if big else Rect2(680,654,345,53)
	if not big and h.line and pointer.y<204: bar = Rect2(337,140,606,56)
	if bar.has_point(pointer):
		return room.orders[h.angle][floori((pointer.x-bar.position.x)*room.n*room.n/bar.size.x)]
	if big or h.line:
		var origin := Vector2(148,151) if big else Vector2(65,142)
		for i in room.coords.size():
			if mappos(i,origin,380 if big else 170).distance_to(pointer)<(23 if big else 11): return i
	if not big:
		for i in room.tiles:
			if Rect2(point(i)-Vector2(76,16),Vector2(152,54)).has_point(pointer): return i
	return -1

func grove_map(origin:Vector2,width:float,large:bool):
	var order:Array = room.orders[h.angle]
	var hover := hovered_id()
	var q := width/(room.n-1)
	var half := minf(26,q*0.36) if large else minf(9,q*0.31)
	for j in range(1,order.size()):
		var p := mappos(order[j-1],origin,width)
		var d := mappos(order[j],origin,width)
		rail(p,d,Color("57798a"),4 if large else 2)
		if large:
			var dir := p.direction_to(d)
			var mid := p.lerp(d,0.5)
			for s in [-1,1]: rail(mid+dir*4,mid-dir*4+dir.orthogonal()*s*5,DIM,2)
	for i in order:
		var p := mappos(i,origin,width)
		var color := marker(i)
		if i==h.tile:
			glow(p,half*3,Color(GOLD,0.8))
			box(p.x-half-4,p.y-half-4,half*2+8,half*2+8,GOLD)
		if i in room.tiles:
			box(p.x-half,p.y-half,half*2,half*2,DEEP)
			var r := half-2
			box(p.x-r,p.y-r,2*r,2*r,color)
			if not room.floor_at(i,false):
				box(p.x-r+2,p.y-r+2,2*r-4,2*r-4,DEEP)
			if large:
				box(p.x-r+2,p.y-r+2,2*r-4,2*r-4,DEEP)
				text(p.x,p.y+6,"%02d"%(room.ranks[h.angle][i]+1),17,color,true,mono)
			if i==room.arch:
				box(p.x-half-2,p.y-half-3,half*2+4,4,PALE)
				box(p.x-half-2,p.y-half,4,half,PALE)
				box(p.x+half-2,p.y-half,4,half,PALE)
		else:
			box(p.x-4,p.y-4,8,8,Color("658095"))
			if large: text(p.x,p.y+5,str(room.ranks[h.angle][i]+1),14,DIM,true,mono)
		if large and (i in room.roots or i in room.silk):
			box(p.x-10,p.y+half-5,20,5,LEAF if i in room.roots else AQUA)
		if i==h.tile: glint(p-Vector2(0,half+8),5,GOLD)
		if i==hover: draw_rect(Rect2(p-Vector2.ONE*(half+6),Vector2.ONE*(2*half+12)),PALE,false,2)

func strip(y:float,x:float,w:float,large:=false):
	var order:Array = room.orders[h.angle]
	var hover := hovered_id()
	var dx := w/order.size()
	var width := minf(45,dx-3)
	box(x,y+4,w,2,Color("415665"))
	for j in order.size():
		var i:int = order[j]
		var cx := x+dx*(j+0.5)
		var color := marker(i)
		if i==hover:
			box(cx-width/2-2,y-3,width+4,17,PALE)
			box(cx-width/2,y,width,11,INK)
		if i in room.tiles:
			box(cx-width/2,y,width,11,color)
			if not room.floor_at(i,true): box(cx-width/2+2,y+2,width-4,7,INK)
		else: box(cx-2,y+3,4,5,Color("678195"))
		if i==room.arch:
			box(cx-6,y-8,12,3,PALE)
			box(cx-7,y-7,3,8,PALE)
			box(cx+4,y-7,3,8,PALE)
		if i==h.tile:
			for u in 4: box(cx-7+2*u,y-13+u*3,14-u*4,3,GOLD)
		if (large and (room.n==4 or j%4==0)) or (room.n==4 and not large):
			text(cx,y+27,"%02d"%(j+1),14,PALE if i==h.tile else DIM,true,mono)

func advice():
	var key := str([h.tile,h.bits,h.line,h.angle])
	if hint_id==key: return
	hint_id = key
	hint_to = -1
	if h.tile==room.arch and h.bits==room.full:
		hint_text = "Press W to step through the arch."
		return
	var route := room.path(h.tile,h.line,h.angle,h.bits)
	if route.is_empty():
		hint_text = "No simple route here. Press Z to go back a move."
		return
	var move:Array = route[0]
	hint_to = move[0]
	var dir := "left" if h.location(hint_to).x<h.location(h.tile).x else "right"
	var num := "%02d"%(room.ranks[h.angle][hint_to]+1)
	match move[3]:
		"fold": hint_text = "Press E to fold the islands back into the grove."
		"unfold": hint_text = "Press E to pull the islands into a single thread."
		"turn": hint_text = "Press W on the wheel to turn the curve."
		"walk": hint_text = "Walk "+dir+" to island "+num+"."
		"jump": hint_text = "Run toward the "+dir+" edge. Jump to island "+num+"."
		"drop": hint_text = "Press S to drop to island "+num+" below."

func message() -> String:
	if h.morph>0: return "Turning the path…" if h.angle!=h.previous_angle else ("Unfolding…" if h.line else "Folding…")
	if hint_on:
		advice()
		return hint_text
	if tip_time>0: return tip
	if h.grounded() and h.tile==room.arch:
		return "W    Enter the open arch" if h.bits==room.full else "The arch needs every gold moth."
	if h.grounded() and h.tile in room.wheels: return "W    Turn the path clockwise. Islands keep their place in the grove."
	if h.grounded() and h.tile in room.roots: return "Leaves only grow in the grove. Move to stone before unfolding."
	if h.grounded() and h.tile in room.silk: return "Silk only holds on the thread. Move to stone before folding."
	if room.id==0:
		if h.line: return "Walk left along the thread to the arch on island 12." if h.bits else "Press E to return to the grove. Jump right to the gold moth."
		if h.bits: return "Press E to unfold. The islands will line up in number order."
		if h.tile==15: return "The pink petal is a bonus. Jump left to gather the gold moth."
	if h.line and room.id==1: return "Walk or jump along the thread. Press E on stone to fold back."
	return room.note

func display():
	box(0,0,1280,56,Color("0a1325f7"))
	box(0,55,1280,2,Color("3b5365"))
	for j in 3:
		box(26+j*8,17+j%2*4,4,19,GOLD)
		box(27+j*8,33 if j==0 else 21,9 if j<2 else 1,4,GOLD)
	text(63,36,"UNSPOOLED",20,PALE)
	text(231,36,"%02d"%(room.id+1),19,JADE,false,mono)
	text(269,36,room.name,20,PALE,false,heavy,260)
	bug(Vector2(569,30),true)
	var total := 0
	for j in room.moths.size():
		if h.bits & (1<<j): total += 1
	text(594,36,"%d / %d"%[total,room.moths.size()],18,GOLD,false,mono)
	blossom(Vector2(691,29),true)
	text(711,36,"Kept" if h.petal else ("Saved" if room.id in petals else "Bonus"),16,PETAL)
	button("map",812,11,101,"Tab   Map")
	button("hint",922,11,93,"H   Hint",hint_on)
	button("menu",1024,11,136,"Esc   Rooms")
	button("sound",1169,11,91,"Muted" if muted else "Sound")
	if h.line and h.morph==0:
		plate(34,90,232,242,Color("0a1526ed"))
		text(150,117,"G R O V E",15,JADE,true,mono)
		grove_map(Vector2(65,142),170,false)
		text(150,366,"E   Return to the grove",17,PALE,true)
		plate(315,91,650,103,Color("0a1526dc"))
		text(640,118,"T H E    T H R E A D",17,PALE,true,mono)
		strip(158,337,606,room.n==4)
		if room.n==8: text(640,225,"Tab   See all 64 positions",18,PALE,true)
	var line := message()
	if overlay=="":
		var hover := hovered_id()
		if hover>=0:
			var p := point(hover)+Vector2(0,17)
			glow(p,64,Color(PALE,0.63))
			draw_rect(Rect2(p-Vector2(76,19),Vector2(152,38)),PALE,false,2)
	if hint_on and h.morph==0 and hint_to>=0 and h.tile!=hint_to:
		var p := point(hint_to)
		p.y -= 73+sin(time*6)*4
		for j in 4: box(p.x-13+3*j,p.y+4*j,26-6*j,4,GOLD)
	box(0,617,1280,103,Color("091324f8"))
	box(0,616,1280,2,Color("446078"))
	var tint := GOLD if hint_on or tip_time>0 or h.tile==room.arch or h.tile in room.wheels else PALE
	text(640,646,line,19,tint,true,heavy,1190)
	button("fold",24,664,143,"E   Fold" if h.line else "E   Unfold",true)
	text(194,688,"A D   Move     Space   Jump     S   Drop     W   Use",16,DIM,false,mono)
	button("undo",1056,664,95,"Z   Undo")
	button("again",1160,664,96,"R   Retry")
	if not h.line: strip(675 if room.n==8 else 669,680,345)
	else:
		text(852,687,"ISLAND   %02d   /   %02d"%[room.ranks[h.angle][h.tile]+1,room.n*room.n],17,JADE,true,mono)

func atlas():
	plate(62,34,1156,650,Color("101c30"))
	text(100,84,"The grove and its thread",28)
	button("back",1016,55,164,"Tab   Return",true)
	grove_map(Vector2(148,151),380,true)
	text(633,146,"HILBERT CURVE     /     %d × %d"%[room.n,room.n],18,JADE,false,mono)
	var entries := [
		[PALE,"Each position has a number, including the empty ones."],
		[PALE,"Press E on stone to line them up in order and back."],
		[GOLD,"Gold moths wake the arch. Stand in it and press W."],
		[PETAL,"Take an optional moon petal through the arch to save it."],
		[LEAF,"Leaves support you in the grove alone."],
		[AQUA,"Silk supports you on the straight thread alone."],
		[ROSE,"Press W on a wheel to turn the path by 90 degrees."],
		[DIM,"A running jump clears one gap. S drops through a ledge."],
		[DIM,"Z rewinds a move, including a fall or a turn. H gives a hint."]
	]
	for j in entries.size():
		var y := 189+38*j
		box(635,y-10,9,9,entries[j][0])
		text(657,y,entries[j][1],17,entries[j][0],false,regular,510)
	var hover := hovered_id()
	var caption := "Hover over either view to match positions. Filled marks support you on the thread."
	if hover>=0:
		var rank:int = room.ranks[h.angle][hover]+1
		var kind := "Stone" if hover in room.stone else ("Silk" if hover in room.silk else ("Leaves" if hover in room.roots else "Gap"))
		caption = "%02d   %s     /     Grove   %s     /     Thread   %s"%[rank,kind,"solid" if room.floor_at(hover,false) else "gap","solid" if room.floor_at(hover,true) else "gap"]
	text(630,555,caption,16,PALE,false,regular,546)
	strip(605,118,1044,true)

func rooms():
	plate(115,38,1050,644,DEEP)
	text(158,94,"The night gardens",31)
	text(640,92,"%02d  moth gates     /     %02d  petals"%[beaten.size(),petals.size()],17,PETAL,true,mono)
	button("back",983,65,136,"Esc   Return")
	for j in 13:
		var x := 158+(j%2)*495
		var y := 126+64*(j/2)
		var rect := Rect2(x,y,469,53)
		var bright := unlocked(j)
		var hot := rect.has_point(pointer) or j==focus_room
		if bright: buttons["room/"+str(j)] = rect
		plate(x,y,469,53,Color("263a4d") if hot else INK,GOLD if hot and bright else Color("37495a"))
		text(x+16,y+34,"%02d"%(j+1),18,JADE if bright else DIM,false,mono)
		text(x+64,y+34,World.ROOMS[j][0] if bright else ("Moon garden" if j==12 else "Sleeping"),19,PALE if bright else Color("8193a6"))
		if j in petals: blossom(Vector2(x+388,y+27),true)
		if j in beaten: glint(Vector2(x+430,y+26),9,GOLD)
	text(655,541,"Finish garden 12 with six saved petals to open garden 13.",17,PETAL,false,regular,457)
	text(158,618,"Select a garden to start it again. Esc resumes your current run.",18,DIM)
	text(158,651,"Arrow keys + Enter     /     M   Sound     /     F11   Fullscreen",16,JADE,false,mono)

func finale():
	plate(288,133,704,450,DEEP)
	for j in 13:
		var p := Vector2(388+j*42,202+sin(j*0.52)*12)
		if j in petals: blossom(p,true)
		elif j in beaten: glint(p,8,GOLD)
	text(640,302,"The moon blooms" if room.id==12 else "The grove is awake",39,PALE,true)
	text(640,353,"A single thread found every corner.",22,JADE,true)
	text(640,414,"%d gardens   /   %d moon petals"%[beaten.size(),petals.size()],18,GOLD,true,mono)
	text(640,454,"Garden 13 is open." if unlocked(12) else "Bring home six moon petals to open the moon garden.",18,PETAL,true)
	button("menu",516,507,248,"Enter   Visit gardens",true)
