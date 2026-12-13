@tool
extends "res://art/pixel.gd"
## Shared set, performer and physics marks for the recorded demonstrations.
## An entire pose depends on one playhead, so reversing a mistake reverses
## everything on screen. The viewer never controls the character.

var landscape
var room := 0
var tilt := 0.0
var clue: Array = []
var r1 := 0.0
var r2 := 0.0
var r3 := 0.0
var r4 := 0.0
var r5 := 0.0
var prop := "bell"
var serial := 1
var beat := 0
var climate := "rain"
var t := 0.0
var clock := 0.0
var c: Array[Color] = []
var hero := Vector2.ZERO
var look := 1
var finish := Vector2.ZERO
var trail := GOLD
var tucked := false
var sail := false
var reach := false
var masked := false
var bad := false
var keys := [2,0,1]
var first := 0.0
var second := 0.0
var third := 0.0
var settled := 0.0
const FLOOR_Y := 120
const HIGH := 65
const PAD := Vector2(247,120)

func u(lo: float, hi: float) -> float:
	return smoothstep(lo,hi,t)

func jump(p: Vector2, q: Vector2, f: float, height: float) -> Vector2:
	return p.lerp(q,f) + Vector2.UP * height * 4*f*(1-f)

func platform(from: float, to: float, height := 120.0):
	ledge(from,height,to-from,170-height,serial)

func runway():
	platform(-1,301)

func ledges():
	platform(-1,78)
	platform(216,301,HIGH)

func flight():
	if tilt!=0:
		var feet := Vector2.DOWN.rotated(tilt)
		line(hero-feet*6,hero-feet*7-feet.orthogonal()*look*14,CORAL,3)
		icon("wayfarer",hero-feet*9,1,Color.WHITE,tilt,look)
		return
	var p := hero
	actor(p,look,Color("d4d7e4") if masked else Color.WHITE)
	if reach:
		line(p+Vector2(1,-6),p+Vector2(look*8,-12),GOLD,3)
		rect(p.x+look*8-1,p.y-14,3,3,PAPER)
	if sail:
		var y := p.y-21
		for i in 7:
			rect(p.x-21+i*6,y+pow(i-3,2)*0.66,6,5,CORAL if i%2 else GOLD)
		for edge in [-19,19]:
			line(p+Vector2(edge,-14),p-Vector2(0,6),PAPER)
	if masked:
		draw_arc(p-Vector2(0,9),9,PI*0.68,PI*2.36,15,INK,4)
	if tucked:
		rect(p.x-8,p.y-5,16,5,c[5])
		line(p+Vector2(-4,0),p+Vector2(0,4),GOLD,2)
		line(p+Vector2(4,0),p+Vector2(0,4),GOLD,2)

func failure_mark(point: Vector2):
	var f := u(0.89,0.97) if room==5 else u(0.76,0.89)
	if f<=0:
		return
	var p := Vector2(clampf(point.x,16,284),clampf(point.y,34,136))
	glow(p,35,CORAL,f*0.7)
	circle(p,9*f,Color(INK,f*0.9))
	hoop(p,9*f,Color(CORAL,f))
	line(p-Vector2(3,3)*f,p+Vector2(3,3)*f,CORAL,2)
	line(p-Vector2(-3,3)*f,p+Vector2(-3,3)*f,CORAL,2)

func chime(p: Vector2, strength := 1.0):
	line(Vector2(p.x,0),p,c[5],2)
	piece(p,2.4,"bell",strength*sin(clock*7.0)*0.25)
	if strength>0.1:
		pulse(p,clock*0.67,GOLD)

func stone(p: Vector2, size := 2.8):
	piece(p,size,"stone")

func streaks(p: Vector2, dir: Vector2, distance: float, amount := 1.0):
	for i in 18:
		var f := fposmod(clock*0.8+i*0.061,1)
		var start := p + dir*distance*f + dir.orthogonal()*(sin(f*4+i*21)*9)
		line(start,start+dir*6,Color(MINT,amount*(0.5+0.38*sin(i))))

func stream(p: Vector2, q: Vector2, flow := 1.0):
	if flow<=0:
		return
	var end := p.lerp(q,flow)
	line(p,end,Color("288aa7"),6)
	line(p,end,MINT,1)
	for i in 9:
		var f := fposmod(i*0.118+clock*1.6,1)
		var v := p.lerp(end,f)+Vector2(2*sin(i),cos(i))
		rect(v.x,v.y,2,2,PAPER)
	glow(end,14,MINT,0.56)

func beam(p: Vector2, q: Vector2, amount := 1.0):
	if amount<=0:
		return
	var end := p.lerp(q,amount)
	line(p,end,Color(GOLD,0.28),8)
	line(p,end,GOLD,3)
	line(p,end,PAPER)
	glow(end,25,GOLD,0.75)

func moth(p: Vector2, loaded := false):
	glow(p,18,MINT)
	icon("moth",p,1.7,Color.WHITE,sin(clock*8)*0.22)
	if loaded:
		glint(p+Vector2(2,7),2,GOLD)
		glow(p+Vector2(2,7),12,GOLD)

func root_line(p: Vector2, q: Vector2, amount := 1.0):
	for j in 35:
		var f := j/34.0
		if f>amount:
			break
		var bud := p.lerp(q,f) + Vector2(sin(j*0.52)*3,cos(j*0.43)*2)
		circle(bud,2,Color("3e9a72"))
		rect(bud.x,bud.y,1,2,Color("b1ef8c"))
		if j%8==4:
			icon("leaf",bud+Vector2(4,-3),1.0,Color.WHITE,0.0,1 if j%16==4 else -1)

func arrows(p: Vector2, count: int, hot: int, mirrored := false):
	rect(p.x-33,p.y-13,66,26,c[5])
	rect(p.x-32,p.y-12,64,24,INK)
	for j in count:
		var centre := p+Vector2((j-1)*19,0)
		var dir: Vector2 = [Vector2.LEFT,Vector2.UP,Vector2.RIGHT][keys[j]]
		if mirrored:
			dir.x *= -1
		var tip := centre + dir*6
		var hue := GOLD if j==hot else MINT
		if j==hot:
			glow(centre,18,hue)
		line(centre-dir*6,tip,hue,2)
		line(tip,tip-dir*4+dir.orthogonal()*4,hue,2)
		line(tip,tip-dir*4-dir.orthogonal()*4,hue,2)

func keyboard_path(centres: Array) -> Vector2:
	var home := Vector2(149,120)
	var f := clampf((t-0.26)/0.60,0,1)*5
	var segment := mini(4,int(f))
	var j := segment/2
	var p: Vector2 = centres[j if bad else keys[j]]
	return jump(home,p,f-segment,20) if segment%2==0 else jump(p,home,f-segment,10)

func weather():
	for i in 46:
		var x := fposmod(i*73.7+serial*23,300)
		var y := fposmod(i*42.41+serial*7,160)
		if climate=="rain":
			y = fposmod(y+clock*91,160)
			rect(x,y,1,3+i%4,Color(c[8],0.22))
		elif climate=="frost":
			rect(x+sin(i+clock)*6,fposmod(y+clock*11,160),1+i%2,1,Color(PAPER,0.64))
		else:
			var p := Vector2(x+sin(clock+i)*4,fposmod(y-6*clock,160))
			var alpha := 0.5+0.4*sin(clock*2+i)
			rect(p.x,p.y,1,1,Color(c[7],alpha))
			if i%6==0:
				glow(p,7,c[7],alpha*0.52)

func foreground():
	for i in 35:
		var x := float((37*i+serial)%307)
		var h := int(3+cos(x*0.112)*3 + pow(absf(x-150)/150,4)*10)
		rect(x,160-h,14,h+3,c[0])
		if i%4==0:
			rect(x+3,156-h,2,5,c[0])
			rect(x,155-h,4,2,c[0])
	for side in [0,W]:
		for i in 4:
			line(Vector2(side,159),Vector2(side+(7+i*4)*(1 if side==0 else -1),133+i*4),INK,3)

func water(y: float):
	var shade := c[4].lerp(c[6],0.21)
	rect(0,y,W,H-y,Color(shade,0.78))
	for i in 54:
		var x := fposmod(i*33.79+clock*4,303)
		var depth := fposmod(i*13.7,H-y)
		rect(x,y+depth,3+i%11,1,Color(c[6],0.13+0.08*sin(i+clock)))
	for i in 30:
		rect(i*10,y+sin(i+clock*2),10,1,Color(c[6],0.65))

func ledge(x: float, y: float, w: float, h: float, salt := 1):
	# A broken masonry edge, lit rim, wet undersides, weeds and hanging roots.
	x = roundf(x)
	y = roundf(y)
	w = roundf(w)
	rect(x,y,w,h,INK)
	var side := c[5].lerp(INK,0.32)
	var cols := int(w/12)
	for row in mini(6,int(h/8)):
		for i in cols:
			var s := posmod(i*67 + serial*31 + row*41 + salt*11,19)
			var dx := x+i*12+row%2*4
			if dx+11>x+w:
				continue
			rect(dx,y+row*8+1,11,7,side.lerp(INK,s*0.03))
			rect(dx+1,y+row*8+2,4,1,Color(c[6],0.10))
	rect(x-1,y,w+2,4,c[5])
	rect(x-1,y,w+2,2,c[6])
	for i in int(w/5):
		var s := posmod(i*17 + serial*13 + salt*7,23)
		var px := x+5*i
		rect(px,y+2,3,s%4,c[5])
		if s<11:
			rect(px,y-1,4,1,c[6].lightened(0.2))
		if s%4==0:
			rect(px,y-4,1,4,c[6])
			rect(px+1,y-2,2,1,c[6])
			rect(px-1,y-5,2,2,c[7])
		if s%6==0 and h>6:
			rect(px+1,y+3,1,4+s,c[5])
			rect(px,y+7+s,3,2,c[6])
			glow(Vector2(px+1,y+8+s),6,c[6],0.42)

func slab(p: Vector2, w := 40.0):
	ledge(p.x-w/2,p.y,w,7,3)
	rect(p.x-w/2+3,p.y+5,w-6,4,c[4])
	rect(p.x-3,p.y+6,6,6,c[5])
	rect(p.x-1,p.y+7,2,2,c[7])

func actor(p: Vector2, facing := 1, hue := Color.WHITE):
	var head := p-Vector2(0,6 if tucked else 9+sin(clock*5)*0.45)
	var fade := hue.a
	glow(head,19,Color(GOLD,fade),0.18*fade)
	for i in 10:
		var v := p+Vector2(-(4+i)*facing,-6+sin(i*0.42+clock*5)*1.5)
		rect(v.x,v.y,2,2,Color(CORAL,fade))
	icon("wayfarer",head,0.83 if tucked else 1.0,hue,0.0,facing)
	if t>0.21 and t<0.81:
		rect(p.x-4+sin(clock*16)*2,p.y-2,3,2,Color(GOLD,fade))
		rect(p.x+1-sin(clock*16)*2,p.y-2,3,2,Color(GOLD,fade))

func piece(p: Vector2, size := 2.0, what := "", angle := 0.0):
	var shape := prop if what.is_empty() else what
	glow(p,19*size,trail,0.32)
	var wobble := 0.0
	if shape in ["moth","bee","crow","fish","bat","feather","kite","leaf"]:
		wobble = sin(clock*6)*0.22
	icon(shape,p,size,Color.WHITE,angle+wobble)

func pulse(p: Vector2, amount: float, tone := MINT):
	for j in 3:
		var v := fposmod(amount+j/3.0,1)
		hoop(p,4+v*34,Color(tone,0.71*(1-v)))
	glow(p,29,tone,0.23)

func burst(p: Vector2, f: float):
	for j in 12:
		var v := Vector2.from_angle(j*TAU/12)*(5+f*(12+7*(j%3)))
		var hit := p+v+Vector2(0,f*f*9)
		rect(hit.x,hit.y,2,2,Color(PAPER if j%2 else trail,1-f))

func trace(start: Vector2, end: Vector2, progress: float, arc := 0.0, tone := GOLD):
	for i in 30:
		var f := i/29.0
		if f>progress:
			break
		var point := jump(start,end,f,arc)
		rect(point.x,point.y,2,1,Color(tone,0.56+sin(clock*4-i)*0.35))
	var head := jump(start,end,progress,arc)
	glow(head,10,tone)
	glint(head,1,tone)


# Three decision windows in a first visit, five on the return.
# A window may include a held chord or a sequence of taps.
func _draw():
	if c.is_empty():
		return
	first = u(0.04,0.28)
	second = u(0.34,0.58)
	third = u(0.65,0.9)
	settled = u(0.89,0.99)
	hero = Vector2(32,120)
	look = 1
	tilt = 0
	masked = false
	reach = false
	sail = false
	tucked = false
	finish = Vector2(247,92)
	weather()
	if room==5:
		r1 = u(0.03,0.18)
		r2 = u(0.22,0.38)
		r3 = u(0.42,0.58)
		r4 = u(0.62,0.78)
		r5 = u(0.82,0.97)
		homecoming()
	else:
		act()
		# A visible detail in the first room can be understood much later.
		if room==0 and not clue.is_empty():
			var p := at(clue[1],clue[2])
			icon(clue[0],p,1.42,Color("eedfbcaa"))
			glint(p-at(6,7),1,GOLD)
	flight()
	foreground()
	if bad:
		failure_mark(finish)
	elif t>0.89:
		burst(finish,settled)
		glint(finish,2.0+sin(clock*8),MINT)

func act():
	pass

func homecoming():
	pass

func at(x: float, y := 120.0) -> Vector2:
	return Vector2(x,y)

func gate(x: int, amount: float, y := 120):
	var p := at(x,y-48)
	for s in [-1,1]:
		rect(x+s*10-2,y-54,5,54,c[4])
		rect(x+s*10-2,y-54,2,54,c[6])
	rect(x-15,y-58,30,8,c[5])
	rect(x-10,y-50,21,50*(1-amount),INK)
	for i in 4:
		rect(x-9+i*5,y-50,2,50*(1-amount),c[5])
	rect(x-10,y-3-47*amount,21,3,GOLD)
	icon("rune",p-Vector2(0,7),1.2)
	if amount>0.2:
		glow(p,28,MINT,amount)
		glint(p-Vector2(0,7),2,MINT)

func plate(x: float, amount: float, y := 120):
	rect(x-18,y-5+3*amount,36,6,GOLD)
	rect(x-14,y-6+3*amount,28,2,INK)
	if amount>0:
		rect(x-14,y-6+3*amount,28,2,MINT)
		glow(at(x,y-4),25,MINT,amount)

func follow(points: Array, f: float, height := 0.0) -> Vector2:
	var scaled := f*(points.size()-1)
	var j := clampi(int(scaled),0,points.size()-2)
	return jump(points[j],points[j+1],clampf(scaled-j,0,1),height)

func border(p: Vector2, width: float, height: float, ink := GOLD):
	draw_rect(Rect2((p-Vector2(width,height)*0.5).round(),Vector2(width,height)),ink,false,2)

func cord(p: Vector2, q: Vector2):
	line(p,q,INK,4)
	line(p,q,CORAL,2)

func sparkle(p: Vector2, shape: String):
	glow(p,24,MINT)
	icon(shape,p,1.8)
