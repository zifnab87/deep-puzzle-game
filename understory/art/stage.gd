extends "res://art/pixel.gd"
## Each tile and clue is read straight from Garden, including during a demo.
const Original = preload("res://art/plays/thread.gd")
const GREEN = Color("98ee9b")
const WATER = Color("0d2032")
const BLUE = Color("75bde6")
const ROSE = Color("ff8867")
const SILVER = Color("94abc6")
const SIGNS = {
	1:["gear","bell"],5:["bell","bell"],6:["snail","shell"],7:["drop"],8:["hare","hare","hare"],
	9:["seed","pot","bone"],11:["fire","lamp","lamp","drop"],12:["gear","gear","gear"],
	13:["box","gear"],14:["stone","gear"],15:["eye","sun"],16:["wheel","wheel"],
	17:["feather","feather"],18:["book","jar"],19:["moth","bone"],20:["eye","eye"],
	21:["drop","seed","seed"],22:["leaf","leaf"],23:["flower","flower","sun"],
	24:["feather"],25:["shell"],26:["sand"],27:["prism","crystal"],30:["gear","wheel"],
	31:["bee","flower","flower"],32:["tree"],33:["sun","drop"],34:["fish","wave"],
	35:["fruit","pot"],37:["drum","bell"],38:["stone"],39:["lamp"],40:["pin","pin","pin"],
	41:["box","gear"],42:["gear"],43:["note","note","note"],44:["seed","bone"],45:["rune","rune"],
	46:["clock"],47:["seed"],48:["wind"],49:["key"],50:["crystal"],51:["star","star"]
}
const CARRIED = {7:"drop",9:"seed",11:"fire",35:"fruit",41:"box",47:"seed"}
const MOBILE = {6:"snail",13:"box",14:"stone",22:"frog",25:"shell",30:"gear",34:"fish",38:"stone",41:"box"}
@onready var landscape = %Landscape
var g
var level
var old = {}
var action = ""
var blend = 1.0
var time = 0.0
var hint = false
var bumped = Vector2.ZERO
var book
var spacing = 26
var ink = Color("27495a")
var flash = 0.0

func open(room,world):
	level = room
	g = world
	action = ""
	blend = 1.0
	old = {}
	spacing = 21 if g.trial>=3 else 26
	if book: book.visible = false
	landscape.arrange(level.id*6+g.trial+17,g.trial,level.biome)
	ink = Color("21465a").lerp(landscape.c[3],0.5)
	queue_redraw()

func original(page,t,miss,data):
	if not book:
		book = Original.new()
		book.landscape = landscape
		add_child(book)
	if not book.visible or book.room!=page or g!=null:
		landscape.arrange(page%5+1,page%5,data.rooms[page].biome)
		book.room = page
		book.serial = page%5+1
		book.beat = page%5
		book.clue = data.foreshadow
		book.climate = data.rooms[page].biome
		book.c = landscape.c
	g = null
	book.visible = true
	book.bad = miss
	book.t = t
	book.clock = 6*t
	book.queue_redraw()
	queue_redraw()

func move(before,k,success):
	old = before
	blend = 0.0
	action = k
	bumped = Vector2(g.DIR.get(k,Vector2i.ZERO)) if not success else Vector2.ZERO
	if success and before.mem!=g.s.mem: flash = 1.0

func advance(dt):
	time += dt
	blend = minf(1,blend+dt/(0.34 if action in ["p","c"] else 0.16))
	flash = maxf(0,flash-dt*2)
	queue_redraw()

func at(q) -> Vector2:
	return Vector2(150,83)+(Vector2(q)-Vector2((g.exit.x+1)*0.5,3))*spacing

func interp(key,now):
	return at(old.get(key,now)).lerp(at(now),smoothstep(0,1,blend))

func _draw():
	if not g: return
	var both = g.trial>=3
	var left = 1 if both else 54
	rect(0,0,300,160,Color("060d22a4"))
	# Shallows, shore plants and visible currents surround the walking surface.
	for i in 94:
		var x = posmod(17*i+31,303)
		var y = posmod(37*i+25,142)+13
		var sway = sin(time+i)*2
		rect(x+sway,y,2+i%8,1,Color(BLUE,0.07+0.07*sin(i+time)))
		if i%7==2:
			rect(x+sway+1,y+2,2,1,Color(MINT,0.45))
	for side in [0,1]:
		for i in (0 if both else 13):
			var x = (1 if side==0 else 299)+(1 if side==0 else -1)*((i*37+side*7)%left)
			var y = 151+int(sin(i)*7)-i%3*3
			var h = 6+(i*19+side*3)%29+maxi(0,30-int(minf(x,300-x)))*2
			line(Vector2(x,y+3),Vector2(x-2,y-h),Color(ink,0.9),2)
			for j in 3:
				icon("leaf",Vector2(x+j*2-2,y-h+j*6),1.0,Color("376664"),0.28*j,1-j%2*2)
			if not both and i in [5,9]:
				glow(Vector2(x-1,y-h-2),14,GOLD,0.43)
				icon("flower",Vector2(x-1,y-h-2),0.85,Color("d9a189"))
	for row in range(1,6):
		for x in range(1,g.exit.x+1):
			var q = Vector2i(x,row)
			var b = g.bed_at(q)
			var t = g.tile_at(q)
			var p = at(q)
			if hint or (b.id in [2,3,7,25,29,32,38,47] and g.taxi(g.m,q)<=1):
				if t=="-": hoop(p,1,Color(MINT,0.32))
			if t=="#":
				rock(p)
			elif t in ["%","&","*"]:
				eclipse(q,p,t,b)
			elif t in ["=",":","~"]:
				bridge(b,q,p,t)
			elif t=="!":
				for n in [-1,0,1]:
					line(p+Vector2(n*6,5),p+Vector2(n*7,-6),ROSE,2)
					line(p+Vector2(n*7,-6),p+Vector2(n*7-3,1),ROSE)
			elif g.floor_at(q) or q==g.h:
				slab(p,q,b)
			elif t!="-" and t.to_upper()==t:
				hoop(p,8,Color(SILVER,0.4))
	if g.tile_at(g.HIDDEN)=="*":
		var nest = at(g.NEST)
		var a = nest-Vector2(12,9)
		line(a,nest+Vector2(-10,6),ROSE,2)
		line(a,nest+Vector2(6,-11),ROSE,2)
		icon("pin",a)
		if hint:
			icon("coin",nest-Vector2(6,23))
			icon("flyer",nest+Vector2(6,-23))
		if g.bob==g.NEST or g.m==g.NEST: hoop(nest,12,GOLD)
	for b in g.beds:
		details(b)
	if both: joinery()
	var end = at(g.exit)
	glow(end,25,GREEN,0.55)
	if g.h!=g.exit:
		for j in 6:
			var phi = j*TAU/6+sin(time)*0.1
			circle(end+Vector2.from_angle(phi)*(5+sin(time*2)*0.6),3,PAPER if j%2 else GREEN)
		circle(end,4,INK)
		circle(end,2,GOLD)
	var f = smoothstep(0,1,blend)
	var kick = sin(PI*blend)
	var pos = interp("h",g.h)
	var moth = interp("m",g.m)
	var from = at(old.get("h",g.h))
	var to = at(g.h)
	var walking = from!=to
	if walking:
		pos.y -= kick*(3 if from.distance_to(to)<28 else 13)
		line(from+Vector2(0,7),pos+Vector2(0,8),Color(PAPER,kick*0.28),2)
	if action in ["w","a","s","d"]: pos += bumped*kick*4
	else: moth += bumped*kick*5
	var hover = Vector2(sin(time*3)*1.5,-4+cos(time*3.1)*1.5)
	if g.m==g.h: hover += Vector2(9*g.s.facing,-10)
	var light = moth+hover
	var pull = action=="p" and blend<1
	if g.h!=g.m and g.direction(g.m-g.h)!=Vector2i.ZERO:
		var beam_end = at(g.line_of_light().back())
		line(pos,beam_end,Color(GOLD,0.32))
		if g.line_of_light().back()==g.m: glint(beam_end,2,GOLD)
	thread()
	if pull:
		line(from,at(old.get("m",g.m)),Color(PAPER,kick),2)
		hoop(from,blend*24,Color(MINT,1-blend))
	if action=="c" and blend<1:
		line(at(old.get("m",g.m)),light,Color(GOLD,1-blend))
	traveller(pos,walking,kick,pull)
	glow(light,23,GOLD,0.64)
	hoop(moth,7,Color(GOLD,0.44))
	var wings = 1.0+sin(time*16)*0.22
	icon("flyer",light,wings,Color("fffdd0"))
	circle(light,2,GOLD)
	glint(light,1,PAPER)
	for b in g.beds:
		var r = g.state(b)
		if r.load and b.id in CARRIED:
			icon(CARRIED[b.id],light+Vector2(5,-6),0.88)
		if b.id==35 and r.n==1 and not r.on:
			icon("fruit",pos+Vector2(8,-5))
	if g.won():
		end = at(g.h)
		for i in 14:
			var a = Vector2.from_angle(i*2.4+time*0.3)
			glint(end+a*(12+fposmod(time*9+i*3,19)),1,GREEN if i%2 else PAPER)
	if g.s.song and (g.trial==5 or g.bed_at(g.h).id in [18,45]):
		glyphs(Vector2(150,149),g.s.song,GOLD)

func slab(p,q,b):
	var d = spacing/2
	var hue = ink.lerp(Color("448b80"),0.19+0.1*sin(q.x+q.y*2))
	if g.tile_at(q)=="-": hue = Color("317877")
	rect(p.x-d,p.y-d+3,spacing,spacing+3,Color("091624"))
	rect(p.x-d+1,p.y-d+1,spacing-2,spacing+2,hue.darkened(0.52))
	rect(p.x-d+1,p.y-d+1,spacing-2,spacing-2,hue)
	rect(p.x-d+3,p.y-d+1,spacing-6,1,Color(MINT,0.42))
	for i in 6:
		rect(p.x-d+2+posmod(i*7+q.x*3,spacing-6),p.y-d+4+posmod(i*11+q.y*13,spacing-7),2,1,Color(INK,0.24))
	if not g.floor_at(q+Vector2i.DOWN):
		for i in 3:
			var x = p.x-d+3+posmod(q.x*4+7*i,spacing-6)
			var l = posmod(q.x*5+i*3,9)
			line(Vector2(x,p.y+d-2),Vector2(x,p.y+d+l),Color("29635e"),2)
			rect(x,p.y+d-2,3,1,Color("7eb782"))
	if b.id==26 and g.tile_at(q)=="a":
		for j in 9: rect(p.x-8+2*j,p.y+5-sin(j)*5,1,1,GOLD)

func rock(p):
	rect(p.x-10,p.y-12,20,24,INK)
	rect(p.x-8,p.y-14,16,19,Color("354259"))
	icon("stone",p-Vector2(0,5),1.9,Color("9fbcc7"))

func bridge(b,q,p,t):
	var active = g.floor_at(q)
	var glow_color = MINT if active else ROSE
	if active or g.h==q:
		slab(p,q,b)
		if active:
			glow(p,18,MINT,0.25+flash*0.25)
			for i in [-1,1]:
				rect(p.x-spacing*0.4,p.y+8*i,spacing*0.8,1,MINT)
	if t==":":
		icon("rope" if not active else "leaf",p)
		hoop(p,10,glow_color)
		return
	if b.id==2:
		# Four petioles curl towards a sleeping bud and flatten under light.
		for i in 4:
			var dir = Vector2.from_angle(PI*0.5*i+0.5)
			var off = 6.0 if active else (2.0+sin(time*2+i)*0.65)
			icon("leaf",p+dir*off,1.0,GREEN if active else Color("8aa397"),i*PI*0.5+1.3)
		circle(p,2,GOLD if active else ROSE)
		return
	if b.id in [3,7,29,39]:
		for j in 4:
			var a = Vector2.from_angle(PI/2*j+0.78)
			circle(p+a*9,1,glow_color if active else SILVER)
		if active: icon({3:"boot",7:"snow",29:"cloud",39:"lamp"}[b.id],p)
		return
	if not active:
		for i in [-1,1]:
			rect(p.x+8*i-2,p.y-9,4,20,INK)
			rect(p.x+8*i,p.y-8,1,16,glow_color)
		for j in [-1,0,1]: rect(p.x-7,p.y+j*6,15,2,Color("984b50"))
		icon("rune",p,0.9,Color("ec8d68"))
	if b.id==33 or t=="~": icon("drop" if t=="~" else "sun",p)

func traveller(p,walking,kick,pull):
	var look = g.s.facing
	var lean = kick*look*0.18 if walking else 0.0
	var crouch = action in ["x","e","p"] and blend<1
	var lift = sin(time*2.7)*0.8+1.0
	var body = p+Vector2(0,-3-lift+(4*kick if crouch else 0))
	var stride = (4*kick if g.s.turn%2 else -4*kick) if walking else 0
	rect(p.x-8,p.y+7,17,3,Color(INK,0.7))
	for side in [-1,1]:
		var foot = p+Vector2(side*(3+stride),7-absf(stride)*0.3*side)
		line(p,foot,INK,4)
		rect(foot.x-1,foot.y,4,2,GOLD)
	var scarf = body+Vector2(-look*6,1)
	var end = scarf+Vector2(-look*(7+absf(stride)),-2+sin(time*4)*2)
	line(scarf,end,Color("a63948"),4)
	line(scarf,end,ROSE,2)
	icon("wayfarer",body,1.29,Color.WHITE,lean,look)
	var hand = body+Vector2(look*7,4+stride)
	if pull or (action in ["U","D","R","L","c"] and blend<1):
		hand = body+body.direction_to(at(g.m)-Vector2(0,6))*10
	if action=="x" and blend<1: hand = p+Vector2(look*6,7)
	line(body+Vector2(look*4,2),hand,Color("248988"),3)
	circle(hand,2,PAPER)
	if g.s.sewing: icon("pin",hand)

func thread():
	var path = g.s.path
	if path.is_empty(): return
	for j in range(1,path.size()):
		line(at(path[j-1]),at(path[j]),INK,4)
		line(at(path[j-1]),at(path[j]),ROSE,2)
		if path[j-1]==path[j]: hoop(at(path[j]),4,ROSE)
	icon("pin",at(path.front())-Vector2(4,4))
	if g.bob!=g.NONE:
		var point = at(g.bob)
		if old.get("bob",g.NONE)!=g.NONE: point = interp("bob",g.bob)
		glow(point,18,GOLD,0.66)
		icon("coin",point,1.2)

func details(b):
	var r = g.state(b)
	var a = g.mark(b)
	var z = g.mark(b,"b")
	var mid = at(Vector2i(b.left+2,3))
	var n = b.id
	if n in [28,46]:
		dial(mid-Vector2(0,42),r.n)
	if n==15 or n==42:
		hoop(mid,10,Color(SILVER,0.68))
		if n==15 or g.bob!=g.NONE:
			var p = at(g.mirror(b,g.m if n==15 else g.bob))
			if absf(p.x-mid.x)<spacing*3.1:
				line(mid,p,Color(SILVER,0.55))
				icon("flyer" if n==15 else "coin",p,1.1,BLUE)
				hoop(p,8,SILVER)
	if n==30:
		line(at(z),at(r.obj),GOLD,3)
	if n==34:
		for i in range(mini(a.x,z.x),maxi(a.x,z.x)+1):
			hoop(at(Vector2i(i,a.y))+Vector2(0,6),2,BLUE)
	if n==50 and r.trace:
		line(at(r.trace.front()),at(r.trace.back()),MINT,2)
	if n==18 and r.code: glyphs(mid-Vector2(0,34),r.code,MINT)
	if n==37 and r.n:
		for j in r.n: circle(at(a)+Vector2(5*j,-10),2,GOLD)
	if n==27 and a in g.line_of_light() and g.h!=a:
		var step = g.direction(g.m-g.h)
		line(at(a),at(a)+Vector2(-step.y,step.x)*spacing,GOLD)
	if n in [4,10,36] and g.bed_at(g.h)==b:
		var step = g.direction(g.m-g.h)
		if step!=Vector2i.ZERO:
			var dest = g.h-step if n==4 else g.m
			if n==36: dest = g.m*2-g.h
			if n==10: dest = g.line_of_light().back()
			if n==4:
				while g.inside(dest) and g.tile_at(dest)=="-": dest -= step
			if g.inside(dest):
				var t = fposmod(time,1)
				var p = at(dest)
				for k in 4:
					circle(at(g.h).lerp(p,(t+k)/4.0),1,PAPER)
				hoop(p,7,GOLD if g.floor_at(dest) else ROSE)
	if n==3 and g.h!=g.m:
		var dir = g.direction(g.h-g.m)
		line(at(g.h),at(g.h)+Vector2(dir)*spacing*1.35,Color(INK,0.72),5)
	if n==19 and g.h!=g.m:
		var p = at(g.h)
		var q = at(g.m)
		var elbow = Vector2(p.x,q.y)
		var other = Vector2(q.x,p.y)
		for point in [elbow,other]:
			line(p,point,Color(MINT,0.6))
			line(q,point,Color(MINT,0.6))
	if n==2 and g.bed_at(g.m)==b:
		for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var p = at(g.m)+Vector2(dir)*(8+fposmod(time*9,13))
			rect(p.x,p.y,2,2,Color(GREEN,0.65))
	if n in [21,39] and g.bed_at(g.h)==b:
		for j in r.n: circle(at(g.h)+Vector2(-3+6*j,-19),2,BLUE if n==21 else GOLD)
	if n==33 and r.n:
		icon("frog",mid-Vector2(0,37),1.6,GOLD if r.n==1 else BLUE)
	if n==51:
		for dest in b.marks.values():
			var rim = at(Vector2i(b.left-1 if dest.x>b.left else b.left+5,dest.y))
			glint(rim,2+sin(time*2),GOLD)
	for q in g.cells:
		if g.bed_at(q)!=b: continue
		var token = g.tile_at(q).to_lower()
		if token not in "abc" and token!="d": continue
		var j = "abcd".find(token)
		var p = at(q)
		var on = r.on or q in r.trace
		if n in [12,16]: on = q in [g.h,g.bob,g.m] if n==12 else r.on
		if n==1: on = q==g.bob
		if n==42: on = g.bob!=g.NONE and g.mirror(b,g.bob)==q
		if n==5: on = r.n>j
		if n==20:
			var line_end = Vector2i(q.x,3)
			if q.x==g.m.x and (q.y-g.m.y)*(3-g.m.y)<0:
				line_end = g.m
				on = true
			line(p,at(line_end),MINT if on else CORAL,2)
		if n==23: on = g.taxi(g.m,q)>=2 if j!=2 else g.m==q
		if n==43: on = q in r.trace
		if n==15: on = q==g.mirror(b) if not j else q==g.m
		if n==45: glyphs(p-Vector2(0,14),"UD" if not j else "RL",PAPER)
		if n==8:
			circle(p,9,INK)
			hoop(p,9,Color("d39358"))
		if n in MOBILE and not j:
			if n==22: icon("leaf",p)
			continue
		if n==34: continue
		if n in [13,14,41] and j==1:
			for side in [-1,1]:
				rect(p.x-8,p.y+side*8,17,1,GOLD)
				rect(p.x+side*8,p.y-8,1,17,GOLD)
		var sprite = SIGNS.get(n,["star"])
		var shape = sprite[mini(j,sprite.size()-1)]
		if n==21 and q in r.trace: shape = "flower"
		if n==11 and q in r.trace: shape = "fire"
		if n==1 and b.marks.size()>1: shape = "bell"
		if n in [9,35] and not j and (r.load or r.on or r.n): continue
		if on:
			glow(p,18,MINT)
			hoop(p,9,MINT)
		if hint:
			hoop(p,11+sin(time*3),Color(GOLD,0.75))
		icon(shape,p+Vector2(0,sin(time*3+j)*0.7),1.26,MINT if on else Color.WHITE)
		if n in [1,5,43,45]:
			var count = (2-j if n==1 and b.marks.size()>1 else j+1)
			for k in count: rect(p.x+4*k-2*(count-1),p.y+7,2,3,GOLD)
		if n==43 and r.load and g.m==q: dial(p-Vector2(0,19),r.n)
	if n in MOBILE:
		var p = at(r.obj)
		if old.has("mem"): p = at(old.mem[b.slot].obj).lerp(p,smoothstep(0,1,blend))
		var mag = 1.8 if n in [25,30,34,38] else 1.4
		if n==25 or n==34: p.y+=5
		if n==13 and r.on: mag = 0.8
		icon(MOBILE[n],p,mag)

func dial(p,n):
	for j in 3:
		var q = p+Vector2(9*(j-1),0)
		circle(q,4,INK)
		circle(q,2,GOLD if j==n else ink)
		if j==2: hoop(q,4,MINT)

func glyphs(p,word,hue):
	var start = p.x-5*(word.length()-1)
	rect(start-6,p.y-6,word.length()*10+2,13,Color(INK,0.92))
	for j in word.length():
		var dir = Vector2(g.DIR[word[j]])
		var q = Vector2(start+10*j,p.y)
		if hint or g.bed_at(g.h).id==18 and g.trial!=5:
			line(q-dir*3,q+dir*3,hue)
			for side in [-1,1]: line(q+dir*3,q+dir.orthogonal()*side*2,hue)
		else:
			# The open side of a wingprint records the direction of travel.
			for side in [-1,1]:
				var rim = dir.orthogonal()*3*side
				line(q-dir*3,q+rim,hue)
				line(q+rim,q+rim+dir*3,hue)
			circle(q,1,hue)

func joinery():
	for i in 2:
		var q = g.CUP if i else g.PIN
		var p = at(q)
		hoop(p,10,MINT if g.seam_open() else GOLD)
		icon(["shell","pin","rune"][g.trial-3],p)
		if g.trial==5:
			var word = g.runes.substr(i*2,2)
			var lit = g.taxi(g.m,q)<=1
			var x = 225 if i else 75
			var top = Vector2(x,11)
			line(p-Vector2(0,10),top,Color(GOLD,0.28))
			glyphs(top,word,PAPER if lit or hint else Color("566185"))
			if lit: glow(top,22,GOLD,0.45)
func eclipse(q,p,token,b):
	if not g.s.eclipse:
		for i in 4:
			rect(p.x-12+6*i,p.y-10,3,1,Color(ROSE,0.2+0.12*sin(time*3+q.x-i)))
		if token=="*": glint(p,1+sin(time*2),Color(ROSE,0.7))
		return
	if token=="&":
		bridge(b,q,p,"=")
		return
	if g.floor_at(q) or g.h==q: slab(p,q,b)
	if token=="*":
		glow(p,22,ROSE)
		for j in 6: circle(p+Vector2.from_angle(j*TAU/6)*5,3,ROSE)
		circle(p,3,PAPER)
	else:
		for i in 4:
			var dir = Vector2.from_angle(PI*i*0.5)
			icon("leaf",p+dir*(6 if g.m==q else 3),1.0,Color("f294ad"),PI*i*0.5)
		circle(p,4,INK)
		hoop(p,5,ROSE)
