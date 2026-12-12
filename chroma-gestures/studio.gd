extends "res://stroke_pad.gd"

const L = preload("res://lessons.gd")
const Move = preload("res://motion.gd")
var room := []
var index := 0
var unlocked := 0
var example := []
var moves := []
var past := []
var target := []
var transition := {}
var started := -2.0
var celebrate := -5.0
var solved := false
var map_open := false
var message := ""
var flash_end := -1.0
var hint_line := PackedVector2Array()
var hint_at := 0.0
var hint_text := ""
var hot := ""
var buttons := {}
var muted := false

func hit(p:Vector2) -> String:
	for id in buttons:
		if buttons[id].has_point(p): return id
	return ""

func button(id:String,x:int,y:int,w:int,h:int,title:String,c:Color,enabled:=true):
	if enabled: buttons[id] = Rect2(x,y,w,h)
	var over := enabled and id==hot
	box(x,y+2,w,h,DEEP)
	box(x,y,w,h,c.darkened(0.52) if enabled else STEEL)
	box(x+1,y+1,w-2,h-3,c if over else PANEL if enabled else DEEP)
	label(x+w/2,y+h/2-3,title,INK if over else c if enabled else DIM,1,true)

func draw_one(p:Vector2,k:int,v:int,lit:=false):
	if v:
		tile(roundi(p.x-k/2),roundi(p.y-k/2),k,v,lit)
	else:
		box(p.x-k/2,p.y-k/2,k-1,k-1,PANEL)
		jewel(p,1,DIM)

func miniature(data:Array,c:Vector2,width:int,height:int):
	if not data: return
	var span := 0
	var high := 0
	for a in data:
		span += a[0].length()
		high = maxi(high,a.size())
	var gap := 9
	var k := maxi(3,mini(30,mini((width-(data.size()-1)*gap)/span,height/high)))
	var x0 := c.x-(k*span+(data.size()-1)*gap)/2
	for a in data:
		for y in a.size():
			for x in a[0].length():
				var p := Vector2(x0+(x+0.5)*k,c.y+(y+0.5-a.size()/2.0)*k)
				var v := int(a[y][x])
				if k>=10: draw_one(p,k,v)
				else: box(p.x-k/2,p.y-k/2,k-1,k-1,accent if v else STEEL)
		x0 += a[0].length()*k+gap

func show_rack():
	var boxes := S.layout(rack)
	for j in rack.size():
		var b:Dictionary = boxes[j]
		var rect:Rect2 = b.rect
		for y in rack[j].size():
			for x in rack[j][y].length():
				draw_one(Move.point(b,x,y),b.k,int(rack[j][y][x]))
		rim(rect.grow(3),GOLD if j in pair_pick or (focus and focus.piece==j) else LILAC)
		if rack.size()>1:
			label(rect.get_center().x,rect.end.y+11,String.chr(65+j),GOLD,1,true)
		if candidate and candidate.op=="P" and candidate.piece==j:
			var start := rect.position
			var end := rect.end
			start[candidate.mode] += b.k*candidate.cut
			end[candidate.mode] = start[candidate.mode]
			draw_line(start,end,GOLD,3)
	if focus:
		var region := chosen_rect(boxes)
		rim(region,GOLD)
		if not hint_line and "R" in room[3]: turn_guide(region)
	if pair_pick:
		var center := join_center()
		jewel(center,10,STEEL)
		box(center.x-6,center.y-1,13,3,GOLD)
		box(center.x-1,center.y-6,3,13,GOLD)
	if plus_line: thread(PackedVector2Array(plus_line),GOLD)

func moving():
	var from:Array = past[-1]
	var a := S.layout(from)
	var b := S.layout(rack)
	var s := transition
	var t := smoothstep(0.0,0.42,clock-started)
	if from.size()>2 or (from.size()>1 and s.op=="P"):
		show_rack()
		return
	for j in from.size():
		var old:Dictionary = a[j]
		var k:int = old.k
		var area := Op.bounds(s,from[j])
		var pivot:Vector2 = old.rect.position+(Vector2(area.position)+Vector2(area.size)/2)*k
		if j==s.piece and s.op in "RF":
			var dest:Vector2 = pivot if s.area.has_area() else b[j].rect.get_center()
			var scale_factor := Vector2.ONE*lerpf(1,float(b[j].k)/k,t)
			var angle := 0.0
			if s.op=="F": scale_factor[s.mode] *= cos(t*PI)
			else: angle = [PI/2,-PI/2,PI][s.mode]*t
			draw_set_transform(pivot.lerp(dest,t).round(),angle,scale_factor)
			for y in range(area.position.y,area.end.y):
				for x in range(area.position.x,area.end.x):
					draw_one(Move.point(old,x,y)-pivot,k,int(from[j][y][x]))
			draw_set_transform(Vector2.ZERO)
		for y in from[j].size():
			for x in from[j][y].length():
				if s.op in "RF" and s.piece==j and area.has_point(Vector2i(x,y)): continue
				var v := int(from[j][y][x])
				var p := Move.point(old,x,y)
				var routes := Move.route(s,from,j,x,y)
				if not routes and v:
					var z := roundi(k*(1-t))
					if z>8: draw_one(p,z,v,true)
				for q in routes:
					if not v and s.op in "GOK": continue
					var end := Move.point(b[q.x],q.y,q.z)
					var pos := p.lerp(end,t)
					if s.op=="W": pos.y += (1 if j else -1)*26*sin(PI*t)
					draw_one(pos,roundi(lerpf(k,b[q.x].k,t)),v)

func trail():
	if hint_line and clock>=hint_at:
		var phase := fposmod(clock-hint_at,2.85)
		var t := minf(1,phase/1.6)
		for i in range(0,hint_line.size(),2):
			jewel(hint_line[i],1,Color(GOLD,0.6))
		if phase<2.35:
			thread(hint_line,GOLD,t)
			if t==1: arrow_tip(hint_line,GOLD)
	if stroke:
		thread(stroke,TEAL if candidate else IVORY)
		if candidate and candidate.op=="R": arrow_tip(stroke,TEAL)

func _draw():
	if not room: return
	buttons.clear()
	backdrop()
	box(0,0,640,34,DEEP)
	for i in 4: box(11+i*5,7+i%2*4,4,10-i%2*4,PAINT[i+1])
	label(38,9,"CHROMA CANON",IVORY)
	for j in 16: box(11+j*6,23,4,3,TEAL if j<unlocked else GOLD if j==index else STEEL)
	label(252,10,"%02d   %s"%[index+1,room[0]],accent,2,true)
	button("materials",373,5,100,22,"G  MATERIALS",TEAL)
	button("sound",480,5,55,22,"M OFF" if muted else "M ON",LILAC)
	button("rooms",542,5,89,22,"TAB  ROOMS",IVORY)
	cabinet(10,43,370,238,accent)
	cabinet(442,43,188,238,TEAL if solved else LILAC)
	for i in 21:
		for j in 12: box(33+i*16,80+j*16,1,1,Color(STEEL,0.43))
	label(26,57,"DRAW HERE" if not solved else "IN TUNE",accent)
	label(329,57,"%d / %d MOVE%s"%[moves.size(),example.size(),"" if example.size()==1 else "S"],IVORY,1,true)
	label(536,57,"TARGET",TEAL if solved else LILAC,1,true)
	box(24,70,342,1,STEEL)
	box(456,70,160,1,STEEL)
	miniature(target,Vector2(536,167),158,155)
	label(536,258,"MATCH EVERY MARK AND GAP",LILAC,1,true)
	draw_set_transform(Vector2(193,76),0,Vector2(0.68,0.68))
	musician(bool(solved) or not stroke.is_empty())
	draw_set_transform(Vector2.ZERO)
	if transition: moving()
	else: show_rack()
	trail()
	for i in example.size():
		var x := 411-(example.size()-1)*4+i*8
		jewel(Vector2(x,224),3,TEAL if i<moves.size() else STEEL)
	if solved: victory()
	else: instruction()
	if map_open: gallery()

func instruction():
	box(0,287,640,32,PANEL)
	var lead:String = "LEARN  "+room[6]
	var tip:String = room[7]
	if moves and not hint_line:
		lead = "LAST  "+Op.title(moves[-1].op)
		tip = "MATCH THE TARGET. H SHOWS THE NEXT STROKE."
	if hint_line: tip = hint_text
	if focus and not hint_line:
		lead = "SELECTED"
		tip = "DRAW ON THE OUTLINE. RIGHT CLICK TO CLEAR."
	if candidate:
		var description := Op.plan_label(candidate,rack)
		lead = description[0]
		tip = description[1]+"   /   RELEASE TO APPLY"
		var result := Op.apply(rack,candidate)
		if moves.size()>=example.size(): tip = "OUT OF MOVES. Z UNDO OR R RESET."
		elif result:
			box(447,289,179,67,DEEP)
			rim(Rect2(447,289,179,67),TEAL)
			label(536,296,"PREVIEW",TEAL,1,true)
			miniature(result,Vector2(536,329),170,44)
		else: tip = "NO FIT. LIFT TO CANCEL."
	elif flash_end>clock: tip = message
	label(17,300,lead,GOLD)
	label(285 if candidate else 386,300,tip,IVORY,1,true)
	button("undo",11,325,70,25,"Z  UNDO",IVORY,not past.is_empty() or not focus.is_empty())
	button("reset",87,325,74,25,"R  RESET",IVORY)
	button("hint",167,325,111,25,"H  WATCH TRAIL",GOLD)
	var words := ""
	for key in room[3]:
		if key=="S": continue
		words += ("   " if words else "")+Op.title(key)
	if not candidate: label(455,334,words,LILAC,1,true)

func victory():
	for i in 38:
		var t := clock-celebrate
		if t>0 and t<1.6:
			var p := Vector2(411,169)+Vector2.from_angle(i*2.7)*(45+i*4)*t+Vector2(0,80*t*t)
			jewel(p,2,Color(PAINT[i%4+1],1-t/1.6))
	box(0,287,640,73,PANEL)
	label(26,299,"ROOM COMPLETE",TEAL,2)
	button("reset",26,322,92,23,"R  RETRY",LILAC)
	var text:String = "OPEN GALLERY" if index==15 else "NEXT   "+str(index+2)+"   "+L.ROOMS[index+1][6]
	buttons["next"] = Rect2(243,296,381,54)
	box(243,300,381,52,BRASS)
	box(243,296,381,50,IVORY if hot=="next" else GOLD)
	label(434,306,text,INK,2,true)
	label(434,329,"CLICK OR PRESS SPACE",INK,1,true)

func gallery():
	buttons.clear()
	box(0,0,640,360,Color(DEEP,0.98))
	button("materials",12,9,100,25,"G  MATERIALS",TEAL)
	label(320,17,"GESTURE BOOK",GOLD,2,true)
	button("rooms",538,9,90,25,"TAB  BACK",IVORY)
	for i in L.ROOMS.size():
		var x := 14+i%4*154
		var y := 51+(i/4)*70
		var id := "visit"+str(i)
		var open := i<=unlocked
		var color:Color = TONES[i/4] if open else STEEL
		cabinet(x,y,145,60,IVORY if hot==id and open else color)
		if open: buttons[id] = Rect2(x,y,145,60)
		label(x+72,y+16,"%02d   "%(i+1)+(L.ROOMS[i][0] if open else "LOCKED"),IVORY if open else DIM,1,true)
		if open: label(x+72,y+33,("DONE   " if i<unlocked else "PLAY   ")+L.ROOMS[i][6],color,1,true)
	label(320,340,"%d / 16 COMPLETE"%unlocked,LILAC,1,true)
