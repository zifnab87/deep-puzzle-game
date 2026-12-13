@tool
extends "res://art/performer.gd"
## Each track has the opening position and one destination per input.
## Keep time local to an input so rewinds and lesson jumps restore every prop.
var family: Dictionary
var beat_index: int
var blend: float
var sheet: Dictionary
var tint: Color
var focus: Vector2
var receiver: Vector2
var points: Array[Vector2] = []
var failed: bool
var lit: float
var name_id: String
var height: float

func route(track: Dictionary) -> Array:
	return track.miss if bad else track.route

func point(pair: Array) -> Vector2:
	return Vector2(pair[0],pair[1])

func pose(track: Dictionary, arc := 0.0) -> Vector2:
	var path := route(track)
	var a := point(path[beat_index])
	var b := point(path[beat_index+1])
	return jump(a,b,blend,arc if a!=b else 0.0)

func act():
	perform([first,second,third])

func homecoming():
	perform([r1,r2,r3,r4,r5])

func perform(phases: Array):
	var page: Dictionary = family.rooms[room]
	sheet = page.stage
	name_id = family.slug
	beat_index = 0
	while beat_index<phases.size()-1 and phases[beat_index]>=1.0:
		beat_index += 1
	blend = phases[beat_index]
	failed = bad and beat_index+1>=int(page.at)
	lit = smoothstep(0.0,0.8,phases.back()) if not bad else 0.0
	tint = MINT.lerp(CORAL,blend if failed and beat_index+1==int(page.at) else float(failed))
	var walk := route(sheet.hero)
	var a := point(walk[beat_index])
	var b := point(walk[beat_index+1])
	var input: String = page.wrong if failed else page.moves[beat_index].keys
	var airborne := b.y<a.y or absf(a.x-b.x)>50 or "jump" in input.to_lower()
	height = minf(26,minf(a.y,b.y)-23) if airborne else 0
	hero = pose(sheet.hero,height)+at(0,12)
	focus = pose(sheet.tool)
	look = -1 if b.x<a.x or (b.x==a.x and focus.x<hero.x) else 1
	tucked = "duck" in input.to_lower() or "dive" in input.to_lower()
	reach = not tucked and blend>0.06 and blend<0.92
	points.clear()
	for item in sheet.props:
		points.append(pose(item,6 if item.icon in ["moth","bee","crow","bat"] else 0))
	receiver = points[0]
	set_floor()
	var lead := focus
	if lead.distance_to(hero-at(0,10))<18:
		lead -= at(look*-8,17)
	# Keep the point of contact fixed. Occupants fan out around it.
	var used := [hero-at(0,10),lead]
	var shown: Array[Vector2] = []
	for j in points.size():
		var p := points[j]
		var item: String = sheet.props[j].icon
		if item=="coin" and page.has("partner"):
			draw_stitches(sheet.props[j])
		var spot := readable_position(p,used)
		shown.append(spot)
		used.append(spot)
		if spot!=p:
			line(p,spot,Color(PAPER,0.5))
		if item in ["fruit","bell","lamp","nest","pot","pin"] and p.y<=74:
			line(at(spot.x,0),spot,c[5],2)
		if item in ["book","door","rune","portal","mirror","eye","key","flag"]:
			medallion(spot,j==0)
		if item in ["door","portal"]:
			arch(spot)
		elif item=="tree":
			root_line(at(spot.x,120),spot)
	signature()
	for j in points.size():
		var pos := shown[j]
		var symbol: String = sheet.props[j].icon
		if j==0:
			glow(pos,32,MINT,lit*0.52)
			glint(pos+at(10,-10),lit*2,MINT)
		piece(pos,2.1 if j==0 else 1.65,symbol)
		if j==0 and lit>0.1:
			hoop(pos,13,Color(MINT,lit*0.77))
	if lead!=focus:
		line(lead,focus,Color(tint,0.78))
	glow(lead,29,tint,0.56)
	circle(lead,10,Color(INK,0.70))
	icon(family.icon,lead,1.85,Color.WHITE,turn_angle())
	if failed and blend>0.5:
		pulse(lead,clock*0.5,CORAL)
	if blend>0.03 and blend<0.96:
		for i in range(1,5):
			var tail := focus.lerp(point(route(sheet.tool)[beat_index]),0.04*i)
			rect(tail.x,tail.y,2,2,Color(tint,0.85-i*0.16))
	finish = lead+at(0,-14) if bad else shown[0]-at(0,13)

func readable_position(origin: Vector2, used: Array) -> Vector2:
	for offset in [Vector2.ZERO, at(0,-21), at(22,0), at(-22,0), at(0,21), at(20,-19), at(-20,-19), at(20,19), at(-20,19)]:
		var candidate: Vector2 = origin+offset
		if not Rect2(13,28,274,113).has_point(candidate):
			continue
		var free := true
		for other in used:
			if candidate.distance_squared_to(other)<361:
				free = false
				break
		if free:
			return candidate
	return origin

func arch(pos: Vector2):
	var base := maxf(pos.y+10,120)
	draw_arc(pos,18,PI,TAU,24,INK,7)
	draw_arc(pos,18,PI,TAU,24,c[6],2)
	for side in [-1,1]:
		var x: float = pos.x+side*18
		rect(x-3,pos.y,7,base-pos.y,INK)
		rect(x-2,pos.y,4,base-pos.y,c[5])
		rect(x-4,pos.y,9,3,c[6])
		rect(x-5,base-4,10,5,c[5])
		line(at(x-side*2,pos.y+3),at(x-side*2,base-4),c[6])

func set_floor():
	# Dark recesses, narrow lit lips, and no scenery highlights behind the performers.
	rect(0,0,W,H,Color(INK,0.49))
	var floor_track: Array = sheet.hero.route
	if room==0 or room==5:
		floor_track = family.rooms[0].stage.hero.route + family.rooms[5].stage.hero.route
	var wet := name_id in ["film","reed","raft","ferry","frost","wake","lock"]
	var lower := false
	var perches := {}
	for coord in floor_track:
		var p := point(coord)
		if p.y>110:
			lower = true
		if p.y<108 and p not in perches:
			perches[p] = true
			slab(p+at(0,12),34)
	if wet or lower:
		if wet:
			water(114.0-6.0*sin(t*PI))
		platform(-1,53)
		platform(247,301)
		ledge(53,148,194,12)
		for coord in floor_track:
			var p := point(coord)
			if p.y==108 and p.x>53 and p.x<247 and not wet and not perches.has(p):
				slab(p+at(0,12),35)
				perches[p] = true
	else:
		runway()
	# The opening's landmark keeps its place through the return.
	if room==0 or room==5:
		var home := point(family.rooms[0].stage.props[0].route[0])
		landmark(home)
	for flip in [false,true]:
		for i in 12:
			var x := 296-4*i if flip else 4*i
			var h := 3+int(21.0*pow(1-i/12.0,2))+posmod(i*serial,7)
			rect(x,0,4,h,INK)
			rect(x,h,4,1,c[5])
			if i%4==0:
				line(at(x,h),at(x,h+7),c[5])

func turn_angle() -> float:
	var delta_x := point(route(sheet.tool)[beat_index+1]).x-point(route(sheet.tool)[beat_index]).x
	if name_id in ["wheel","ratchet","gear","spool","bobbin"]:
		return (beat_index+blend)*PI
	if name_id in ["film","raft","echo","mirror","press","hinge","flask"]:
		return sin(blend*PI)*signf(delta_x+0.5)*1.5
	return 0.08*sin(clock*3)

func medallion(p: Vector2,main: bool):
	var color := c[5].lerp(MINT,lit if main else 0.0)
	circle(p,14,INK)
	hoop(p,13,color)
	for k in 4:
		var corner := p+Vector2.from_angle(k*PI/2)*14
		rect(corner.x-1,corner.y-1,3,3,color)

func draw_stitches(item: Dictionary):
	var prev := point(item.route[0])
	for j in range(1,item.route.size()):
		var end := point(item.route[j])
		cord(prev,end)
		prev = end

func path_line(track: Dictionary, hue: Color, thick := 2.0):
	var path := route(track)
	for k in beat_index:
		line(point(path[k]),point(path[k+1]),hue,thick)
	line(point(path[beat_index]),pose(track),hue,thick)

func signature():
	var p := focus
	var q := receiver
	var anchor := points[1] if points.size()>1 else point(sheet.tool.route[0])
	var foot := hero-at(0,3)
	var power := 0.22+0.78*blend
	match name_id:
		"dew":
			var sun := anchor
			for i in points.size():
				if sheet.props[i].icon in ["sun","mirror","lamp"]:
					sun = points[i]
			for offset in [-5,5]:
				line(sun,p+at(0,offset),Color(GOLD,0.58))
				line(p+at(0,offset),q if not failed else q+at(30,-23),Color(PAPER,0.7))
			glow(q if not failed else q+at(30,-23),25,GOLD,power)
			hoop(p,11,Color(MINT,0.8))
		"shade":
			var edge := p if not failed else p.lerp(foot,blend)
			line(foot-at(0,7),edge-at(0,3),Color(INK,0.86),12)
			root_line(foot,edge)
		"film":
			var y := 114-6*sin(t*PI)
			for s in [-1,1]:
				var contact := p+at(10*s,6)
				if absf(contact.y-y)<14:
					hoop(contact,4,MINT)
			hoop(p+at(0,14),12+2*sin(clock*2),MINT)
			glint(p+at(-7,7),1,PAPER)
		"reed":
			var top := at((p.x+q.x)/2,minf(64,minf(p.y,q.y)-8))
			for end in [p,q]:
				line(top,end,INK,7)
				line(top,end,c[6],4)
				stream(top,end,0.46 if failed else 1.0)
			if failed or room==3:
				circle(top,4,INK)
				hoop(top,4,PAPER)
		"raft":
			var dir := (anchor-p).normalized()
			for i in [-1,1]:
				var eye := p+at(14*i,1+sin(clock+i)*3)
				circle(eye,6,INK)
				hoop(eye,5,c[6])
				circle(eye+dir*2,2,tint)
			line(p+at(-17,7),p+at(17,7),GOLD,3)
		"echo":
			if beat_index==0:
				pulse(p,1-blend,tint)
			elif beat_index==1:
				icon("note",p-at(0,15),1.2)
			else:
				pulse(p,blend,tint)
				trace(p,q,0.35 if failed else blend,10,tint)
		"snail":
			path_line(sheet.tool,Color(MINT,0.58),3)
			for i in range(beat_index+1):
				var mark := point(route(sheet.tool)[i])
				line(mark+at(0,4),mark+at(0,10),GOLD)
			if blend>0.85:
				pulse(p,clock,tint)
		"grain":
			for dest in [anchor,q]:
				line(p,dest,INK,8)
				line(p,dest,c[5],5)
				trace(p,dest,0.4 if failed else blend,0,tint)
			path_line(sheet.tool,GOLD)
		"hush":
			for i in mini(2,beat_index+1):
				var note := p+at(-6+i*12,-17)
				hoop(note,6,tint)
				icon("note",note,1)
			hoop(p,23+sin(clock)*4,Color(tint,0.55))
		"toll":
			pulse(p,clock*0.56,GOLD)
			trace(q,p,fposmod(clock,1),9,tint)
		"plumb":
			var nail := anchor
			for i in points.size():
				if sheet.props[i].icon=="pin":
					nail = points[i]
			cord(nail,p)
			hoop(nail,4,GOLD)
			var radius := p.distance_to(nail)
			if radius>1:
				draw_arc(nail,radius,0.65,2.5,35,Color(tint,0.44),1.0)
		"wheel":
			path_line(sheet.tool,Color(GOLD,0.43))
			hoop(p,15,GOLD)
			for i in 8:
				var spoke := Vector2.from_angle(turn_angle()+TAU*i/8)
				line(p+spoke*9,p+spoke*15,PAPER if i==0 else c[6],2)
		"magnet":
			for i in [-1,1]:
				trace(p,q,1,i*15,Color(tint,0.75))
			for j in 9:
				var fleck := q.lerp(p,fposmod(clock+j*0.117,1.0))
				rect(fleck.x,fleck.y,3,2,GOLD)
		"ratchet":
			var up := -1 if room in [1,4] else 1
			for i in 10:
				var y := 128-i*9
				var hue := tint if (y-p.y)*up>0 else c[5]
				rect(p.x-5,y,9,5,INK)
				line(at(p.x-5,y),at(p.x+5,y+up*4),hue,3)
			line(p+at(-25,7),p,GOLD,4)
		"spool":
			var end := at(0 if room>=2 else q.x,q.y)
			cord(end,p)
			cord(p,foot)
			for i in 8:
				glint(end.lerp(p,fposmod(i*0.125+clock*0.21,1)),1,GOLD)
		"plate":
			var pivot := point(sheet.tool.route[1])
			border(p,45,36,GOLD)
			rect(p.x-21,p.y-17,42,34,Color(c[5],0.48))
			if beat_index>0:
				icon(sheet.props[0].icon,p,2,Color(tint,0.8),0.0,-1)
				border(pivot,43,33,Color(tint,0.35))
				if failed:
					line(p-at(12,9),p+at(12,9),CORAL,3)
		"prism":
			var spread := 25.0 if room!=2 or failed else 25*(1-power)
			beam(anchor,p)
			for i in [-1,1]:
				var end := q+at(0,i*spread)
				var hue := MINT if i<0 else CORAL
				line(p,end,Color(hue,0.24),6)
				line(p,end,hue,2)
				glow(end,19,hue)
		"mirror":
			var pinned := point(route(sheet.tool)[1])
			var ghost := pinned if beat_index>0 and not failed else p
			icon(sheet.props[0].icon,ghost-at(0,14),1.6,Color(MINT,0.84),0,-1)
			glow(ghost,27,MINT)
			border(p,26,34,c[6])
			line(p,ghost,Color(MINT,0.44))
		"iris":
			for i in [-1,1]:
				var edge := p+at(i*(14+absf(p.x-q.x)*0.25),0)
				draw_arc(edge,23,PI*(0.5+i*0.5),PI*(1.5+i*0.5),22,tint,2)
			line(p,q,Color(tint,0.48))
			icon(sheet.props[0].icon,p-at(0,16),1.15,Color(c[7],0.8))
		"wick":
			path_line(sheet.tool,INK,6)
			path_line(sheet.tool,Color(GOLD,0.82),2)
			if room!=2 or beat_index==0:
				for i in 9:
					var f := fposmod(clock+i*0.12,1)
					rect(p.x+6*sin(3*i+clock),p.y-22*f,2,3,Color(GOLD,1-f))
			else:
				icon("drop",p-at(0,12),1.2)
		"ant":
			path_line(sheet.tool,Color(GOLD,0.6))
			for j in 9:
				var pos := p.lerp(q,fposmod(clock*0.25+j*0.11,1))
				circle(pos,2,INK)
				circle(pos+at(2,-1),1,MINT)
				rect(pos.x,pos.y-4,2,2,GOLD)
		"pollen":
			path_line(sheet.tool,Color(GOLD,0.46))
			for j in 12:
				var edge := p+Vector2.from_angle(j*TAU/12)*19 if room in [1,5] else p+at(j*4-22,5)
				var drift := 1.0 if failed else 1.0-lit
				var spot := edge+Vector2.from_angle(clock*3+j)*drift*(6+j)
				circle(spot,2,INK)
				glint(spot,1,GOLD)
		"graft":
			root_line(anchor,p,t*3)
			root_line(p,q,0.3 if failed else smoothstep(0.3,0.8,t))
			for i in 4:
				glint(anchor.lerp(p,fposmod(clock*0.42+i*0.25,1)),1,MINT)
		"web":
			for dest in [q,anchor,at(40,0),at(245,0)]:
				line(p,dest,Color(PAPER,0.62))
			for i in range(1,4):
				var scale_factor := i*0.18
				line(p.lerp(q,scale_factor),p.lerp(anchor,scale_factor),Color(MINT,0.51))
			circle(p.lerp(q,blend),3,INK)
		"molt":
			var cast := point(route(sheet.hero)[1])
			if beat_index>0:
				icon("wayfarer",cast,1.1,Color(MINT,0.56),0,-1)
				line(cast,cast+at(12,-5),GOLD,2)
				line(cast,cast+at(-12,-5),GOLD,2)
			path_line(sheet.tool,Color(c[7],0.5))
		"anchor":
			var post := point(sheet.hero.route[0])+at(0,-20)
			if room in [2,5]:
				post = q if room==2 else anchor
			line(post,post+at(0,22),GOLD,3)
			for i in 18:
				var pos := post.lerp(p,i/18.0)
				rect(pos.x,pos.y+sin(i*PI/18)*9,2,1,GOLD)
			if beat_index>=2:
				pulse(post,blend,tint)
		"cursor":
			var cross := p if failed else point(sheet.tool.route[0])
			for i in 4:
				var dir := Vector2.from_angle(PI*i/2)
				line(cross+dir*11,cross+dir*17,GOLD,2)
			for i in 12:
				var x := fposmod(i*29.0-hero.x*0.55,300)
				rect(x,91,9,2,Color(c[6],0.48))
			if room>=2:
				draw_arc(cross,25,0,PI*blend,16,MINT,1)
		"flask":
			var direction := (q-p).normalized()
			if direction==Vector2.ZERO:
				direction = Vector2.UP
			hoop(p,13,MINT)
			if room not in [1,3]:
				streaks(p,direction,55,power)
			else:
				for i in 4:
					hoop(p+direction*(i*9),8+sin(i+clock)*3,MINT)
		"receipt":
			path_line(sheet.tool,Color(c[6],0.85))
			var origin := point(sheet.tool.route[0])
			border(origin,19,23,GOLD)
			icon("rune",origin,1.3)
			for k in range(beat_index+1):
				var stamp := point(route(sheet.tool)[k])
				hoop(stamp,7,Color(GOLD,0.68))
				line(stamp-at(5,2),stamp+at(5,2),GOLD)
			if beat_index>=2:
				trace(p,origin,blend,5,tint)
		"wake":
			path_line(sheet.tool,Color(MINT,0.38),6)
			for i in 24:
				var x := i*4-44
				var y := 4*sin(i*0.52-(2.0 if beat_index==1 else clock)*5)
				var spot := p+at(x,y*(1-absf(x)/55))
				rect(spot.x,spot.y,4,2,Color(PAPER,1-absf(x)/50))
		"frost":
			path_line(sheet.tool,PAPER,3)
			for i in 12:
				var pos := p+at(i*4-22,8+sin(i)*3)
				rect(pos.x,pos.y,4,3,c[6])
				line(pos,pos+at(2,7+sin(i*13)*4),PAPER)
			if room>0 and lit>0:
				streaks(p,(q-p).normalized(),42,lit)
		"ember":
			for i in range(beat_index+1):
				var warm := point(route(sheet.tool)[i])
				glow(warm,22,CORAL,0.6)
				hoop(warm,8,Color(CORAL,0.58))
			glow(p,35,GOLD)
			trace(p,q,blend,9,GOLD)
		"sand":
			for i in range(beat_index+1):
				var track := point(route(sheet.hero)[i])
				rect(track.x-4,track.y+9,8,3,GOLD)
			var neck := p-at(0,12)
			for i in [-1,1]:
				for j in [-1,1]:
					line(neck,neck+at(i*8,j*9),PAPER)
				line(neck+at(-9,i*9),neck+at(9,i*9),GOLD)
			for k in 4:
				rect(neck.x+k*3-5,neck.y+(-6 if k>beat_index else 6),2,2,GOLD)
		"ratios":
			var centre := at(150,78)
			hoop(centre,47,Color(c[6],0.65))
			for j in 12:
				glint(centre+Vector2.from_angle(j*PI/6)*47,1,GOLD)
			line(centre,p,GOLD,3)
			line(centre,centre+Vector2.from_angle(clock*1.6)*39,tint,3)
			circle(centre,5,INK)
			circle(centre,3,PAPER)
		"ash":
			var aim := q if not failed else p
			for i in 34:
				var dust := Vector2.from_angle(i*2.4)
				var drift := p+dust*(10+i*0.68)+at(0,sin(clock+i)*7)
				var corner := aim+dust*13/maxf(absf(dust.x),absf(dust.y))
				var grain := drift.lerp(corner,lit)
				rect(grain.x,grain.y,2,2,PAPER if i%2 else c[6])
		"hinge":
			var angle := (float(beat_index)+blend)*PI*0.5
			var x := Vector2.from_angle(angle)*30
			var y := x.orthogonal()*0.55
			for i in [-1,1]:
				line(p+i*x-y,p+i*x+y,c[6],4)
				line(p-x+i*y,p+x+i*y,GOLD,2)
				circle(p+i*x-y,3,MINT)
		"chalk":
			var target_x := q.x if not failed else anchor.x
			var start_x := minf(target_x,p.x)
			for i in range(0,int(absf(target_x-p.x)),5):
				rect(start_x+i,p.y,3,1,PAPER)
			if room in [2,4,5]:
				line(at(0,p.y),at(22,p.y),tint,2)
				line(at(278,p.y),at(300,p.y),tint,2)
			for i in [-1,1]:
				line(at(target_x-5,p.y-5*i),at(target_x+5,p.y+5*i),tint,2)
		"ladder":
			var base := point(sheet.tool.route[0])
			var normal := (p-base).normalized().orthogonal()*10
			for i in [-1,1]:
				line(base+normal*i,p+normal*i,GOLD,2)
			for i in 7:
				var pos := base.lerp(p,fposmod((i+blend)/7,1))
				line(pos-normal,pos+normal,c[6],3)
		"kite":
			cord(foot,anchor)
			cord(anchor,p)
			hoop(anchor,5,GOLD)
			streaks(p+at(0,30),Vector2.UP,54,0.65)
			for i in 6:
				var tip := p+at(sin(clock*3-i)*5,10+4*i)
				rect(tip.x,tip.y,4,3,CORAL if i%2 else GOLD)
		"lock":
			var w := clampf(24+0.38*absf(p.x-anchor.x),25,95)
			var floor_y := 130.0
			var level := floor_y-2350/w
			rect(p.x-w,level,2*w,floor_y-level,Color("247999aa"))
			for i in [-1,1]:
				line(at(p.x+i*w,level-8),at(p.x+i*w,floor_y),GOLD,4)
			line(at(p.x-w,level),at(p.x+w,level),MINT,2)
		"brood":
			var egg := p-at(0,4)
			for i in [-1,1]:
				var opening: float = 14*lit*i
				draw_arc(egg+at(0,opening),14,PI*0.5*(i-1),PI*0.5*(i+1),18,PAPER,3)
			var dir := (p-point(route(sheet.tool)[beat_index])).normalized()
			if dir!=Vector2.ZERO:
				line(p+dir*12,p+dir*23,GOLD,2)
				glint(p+dir*23,2,tint)
		"post":
			for j in range(beat_index+1):
				var perch := point(route(sheet.tool)[j])
				icon("feather",perch+at(0,blend*10),1.2,Color(PAPER,0.82),blend*0.5)
			pulse(foot,clock*0.6,tint)
			trace(foot,p,blend,19,GOLD)
		"ferry":
			var landing := point(route(sheet.tool)[beat_index+1])
			var launch := point(route(sheet.tool)[beat_index])
			line(launch,landing,Color(INK,0.86),7)
			trace(launch,landing,blend,23,MINT)
			if blend>0.6:
				hoop(landing,36*(blend-0.6),tint)
				hoop(landing,74*(blend-0.6),Color(tint,0.43))
		"sieve":
			var dx := 6.0+4*blend
			for i in range(-3,4):
				line(p+at(i*dx,-11),p+at(i*dx,11),c[6])
				line(p+at(-dx*3,3*i),p+at(dx*3,3*i),GOLD)
			for i in 15:
				var pos := p+at(i*17%51-24,-38+fposmod(clock*35+i*17,75))
				if i%2==1 and not failed:
					pos.y = minf(pos.y,p.y-10)
				circle(pos,1+i%2,PAPER)
		"den":
			path_line(sheet.tool,INK,16)
			path_line(sheet.tool,Color(c[6],0.54),2)
			hoop(q,16,c[5])
			hoop(q,13,GOLD)
			for j in 9:
				var pos := p+Vector2.from_angle(clock+2*j)*(10+j)
				rect(pos.x,pos.y,2,2,c[7])
		"rubbing":
			var centre := p+at(0,7)
			rect(centre.x-23,centre.y-15,46,30,Color("d4ad75"))
			border(centre,46,30,INK)
			for i in 12:
				var pos := centre+at(-19+posmod(i*13,31),-12+2*i)
				rect(pos.x,pos.y,7,1,Color(INK,0.27))
			var sign_x := -1 if beat_index>0 and not failed else 1
			icon(sheet.props[0].icon,centre+at(13*sign_x,-2),1.25,Color(INK,0.8),0,sign_x)
			rect(centre.x+sign_x*21-3,centre.y+8,6,9,INK)
		"knot":
			var radius := 32.0-17.0*blend
			if failed:
				radius = 32
			cord(foot,p)
			hoop(p,radius,INK)
			hoop(p,radius-1,CORAL)
			hoop(p,radius-2,CORAL)
			cord(p+at(radius,0),q)
		"flock":
			for j in range(beat_index+1):
				var start := point(route(sheet.tool)[j])
				var end := point(route(sheet.tool)[j+1])
				var dir := (end-start).normalized()
				if dir!=Vector2.ZERO:
					var centre := start.lerp(end,0.5)
					line(start,end,Color(GOLD,0.5))
					icon("feather",centre,1.3,Color.WHITE,dir.angle()+PI/4)
					circle(centre-dir*8,2,INK)
			streaks(p,(q-p).normalized(),29,power)
		"lantern":
			hoop(p,23,GOLD)
			var angle := (beat_index+blend)*PI*0.5
			for i in 4:
				glint(p+Vector2.from_angle(i*PI*0.5)*23,2,tint)
			var ray := Vector2.from_angle(angle)
			if not failed and beat_index==phases_last():
				ray = ray.lerp((q-p).normalized(),blend)
			line(p,p+ray*76,Color(GOLD,0.24),12)
			beam(p,p+ray*65)
		"burrow":
			path_line(sheet.tool,INK,9)
			path_line(sheet.tool,Color(tint,0.58))
			var prev := point(route(sheet.tool)[beat_index])
			for i in 10:
				var speck := p.lerp(prev,fposmod(clock*0.67+i*0.1,1))
				rect(speck.x,speck.y+3*sin(clock+i),2,2,PAPER)
			if room==5 and lit>0:
				var hub := at(115,86)
				var arc := 0.0
				var last := hub+at(-42,0)
				for k in 41:
					arc = TAU*k/40.0
					var spot := hub+at(-42*cos(arc),-27*sin(arc))
					cord(last,spot)
					last = spot
				icon("bell",hub-at(0,27),1.6)
				icon("coin",hub+at(-42*cos(lit*TAU),-27*sin(lit*TAU)),1.5)

func phases_last() -> int:
	return 4 if room==5 else 2

func landmark(home: Vector2):
	var dark := Color(INK,0.78)
	var rim := Color(c[6],0.47)
	match name_id:
		"dew","shade","grain","ant","pollen","graft","den","brood","post","ferry":
			var base := at(home.x-20,120)
			var fork := at(home.x-29,71)
			var end := home+at(1,11)
			for i in 3:
				var p := [base,fork,end][i] as Vector2
				var q := [fork,end,home+at(29,-12)][i] as Vector2
				line(p,q,INK,12-i*3)
				line(p+at(0,-2),q+at(0,-2),c[5],5-i)
				for k in 5:
					var v := p.lerp(q,k/5.0)
					circle(v+at(-8,4),5,c[4])
					if k%2:
						icon("leaf",v+at(-7,-3),1.2,Color(c[6],0.7))
		"wheel","spool","ratchet","ratios","plumb","magnet","toll","sand":
			var axle := at(home.x,74)
			circle(axle,39,dark)
			for radius in [13,34,38]:
				hoop(axle,radius,c[5])
			for i in 16:
				var dir := Vector2.from_angle(i*PI/8)
				line(axle+dir*36,axle+dir*42,rim,4)
				if i%2==0:
					line(axle+dir*10,axle+dir*34,c[5],3)
			circle(axle,6,INK)
			hoop(axle,6,rim)
		"plate","mirror","prism","iris","rubbing","knot","flock","lantern","burrow":
			var mid := at(150,76)
			rect(91,30,118,89,dark)
			border(mid,118,92,c[5])
			border(mid,110,84,rim)
			for i in 8:
				var side := -1 if i%2 else 1
				var centre := mid+at(side*62,-36+(i/2)*24)
				circle(centre,5,INK)
				hoop(centre,4,c[5])
		"film","reed","raft","wake","lock","frost":
			var spout := at(56,44)
			rect(46,0,20,42,INK)
			rect(43,38,26,6,c[5])
			for j in 17:
				var pos := spout+at(j-8,fposmod(j*23+clock*48,69))
				rect(pos.x,pos.y,1,7,Color(MINT,0.52))
			hoop(at(56,114),7+3*sin(clock*3),rim)
		_:
			for i in [-1,1]:
				var side := at(150+91*i,75)
				rect(side.x-8,20,16,101,dark)
				rect(side.x-6,20,2,100,c[5])
				for j in 5:
					rect(side.x-10,23+22*j,20,3,c[5])
				icon(family.icon,side-at(0,38),1.45,Color(rim,0.65))
