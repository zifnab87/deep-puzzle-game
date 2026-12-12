extends Node2D
const C = preload("res://contracts.gd")
const F = preload("res://factory.gd")
const TILE = 80
const ORIGIN = Vector2(44,100)
const BASE = Color("101b25")
const BLACK = Color("08121e")
const PANEL = Color("182b39")
const BORDER = Color("405669")
const STEEL = Color("728a98")
const TEXT = Color("f6f1db")
const MUTED = Color("a4bbc2")
const HONEY = Color("ffca63")
const PEACH = Color("fc8b55")
const MINT = Color("68edd1")
const ROSE = Color("ff7a83")
const LILAC = Color("b99bf7")
const BLUE = Color("6dc1fa")
const WHITE = Color("ffffff")
const ROCK = Color("263549")
var regular := SystemFont.new()
var heavy := SystemFont.new()
var mono := SystemFont.new()
var clock := 0.0
var stars := []
var sprigs := []
var bolted := []
var pointer := Vector2(-1,-1)
var buttons := {}

func setup_art():
	regular.font_names = PackedStringArray(["Segoe UI","DejaVu Sans"])
	heavy.font_names = regular.font_names
	heavy.font_weight = 730
	mono.font_names = PackedStringArray(["Consolas","DejaVu Sans Mono"])
	mono.font_weight = 750
	var rng := RandomNumberGenerator.new()
	rng.seed = 912
	for j in 145: stars.append(Vector2(rng.randi_range(0,1280),rng.randi_range(0,720)))
	for j in 55:
		var x := rng.randi_range(0,862)
		var y := rng.randi_range(65,99) if j%2==0 else rng.randi_range(583,622)
		if j%4==0:
			x = rng.randi_range(0,36) if j%8==0 else rng.randi_range(833,865)
			y = rng.randi_range(66,619)
		sprigs.append(Vector2(x,y))
	for j in 60:
		bolted.append([rng.randi_range(0,27),rng.randi_range(0,28),rng.randf()])

func point(i:int) -> Vector2:
	return ORIGIN+Vector2(i%F.W,floori(i/float(F.W)))*TILE+Vector2.ONE*TILE/2

func cell_at(p:Vector2) -> int:
	var v := (p-ORIGIN)/TILE
	if v.x<0 or v.x>=F.W or v.y<0 or v.y>=F.H: return -1
	return floori(v.x)+F.W*floori(v.y)

func box(x:float,y:float,w:float,h:float,col:Color):
	draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),col)

func frame(x:float,y:float,w:float,h:float,col:Color,edge:Color):
	box(x+4,y,w-8,h,edge)
	box(x,y+4,w,h-8,edge)
	box(x+5,y+2,w-10,h-4,col)
	box(x+2,y+5,w-4,h-10,col)

func label(x:float,y:float,s:String,sz:int,col:Color=TEXT,font:Font=heavy,centre:=false,limit:=0.0):
	while limit>0 and sz>11 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>limit: sz -= 1
	if centre: x -= font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*0.5
	draw_string(font,Vector2(roundf(x),roundf(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func para(x:int,y:int,s:String,w:int,sz:=17,col:=TEXT,max_lines:=4):
	draw_multiline_string(regular,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,w,sz,max_lines,col)

func btn(id:String,x:float,y:float,w:float,h:float,s:String,color:=MUTED,lit:=false):
	var r := Rect2(x,y,w,h)
	buttons[id] = r
	var hot := r.has_point(pointer)
	var ink := HONEY if lit else (Color("324956") if hot else PANEL)
	frame(x,y,w,h,ink,HONEY if hot or lit else BORDER)
	label(x+w/2,y+h/2+6,s,16,BLACK if lit else (TEXT if hot else color),heavy,true,w-10)

func target(p:Vector2) -> String:
	for name in buttons:
		if buttons[name].has_point(p): return name
	return ""

func accent(k:String) -> Color:
	match k:
		"mine","scale","rival": return HONEY
		"ship","sum","north","inverse": return MINT
		"delay","mix","odds": return LILAC
		"shift","gap","plan": return BLUE
		"strike","wave","south": return ROSE
	return PEACH

func pix_line(a:Vector2,b:Vector2,w:int,c:Color):
	if is_equal_approx(a.x,b.x) or is_equal_approx(a.y,b.y):
		box(minf(a.x,b.x)-w*0.5,minf(a.y,b.y)-w*0.5,absf(a.x-b.x)+w,absf(a.y-b.y)+w,c)
	else: draw_line(a.round(),b.round(),c,w)

func spark(p:Vector2,c:Color,r:=4):
	box(p.x-1,p.y-r,2,r*2,c)
	box(p.x-r,p.y-1,r*2,2,c)

func shrub(x:int,y:int,j:int):
	for i in 4:
		var px := x+(i-2)*7
		var h := 7+(i*7+j)%17
		var c:Color = [Color("164647"),Color("247066"),Color("3c9571"),Color("68bb7a")][(i+j)%4]
		var dx := 1 if i>=2 else -1
		box(px,y-h,4,h,c.darkened(0.27))
		box(px+3*dx,y-h,5,h*0.65,c)
		box(px+5*dx,y-h-4,4,6,c.lightened(0.09))
		if j%6==0:
			box(px-1,y-h-5,6,6,PEACH)
			box(px-1,y-h-5,3,3,HONEY)

func landscape():
	box(0,0,1280,720,BLACK)
	for j in 45:
		box(0,58+j*14,884,14,Color("19394c").lerp(Color("0a1f2c"),j/44.0))
	for j in stars.size():
		var p:Vector2 = stars[j]
		var x := fmod(p.x+clock*(5+j%3),1280)
		box(x,p.y,5+j%24,2,Color("295268"))
	for x in [9,851]:
		box(x-3,104,19,510,BLACK)
		box(x,101,12,513,Color("803e30"))
		box(x+3,101,4,513,Color("d47a46"))
		for j in 10: box(x-3,109+j*52,18,8,STEEL)
	for j in sprigs.size(): shrub(int(sprigs[j].x),int(sprigs[j].y),j)
	frame(31,96,828,507,BLACK,BLACK)
	frame(32,87,824,507,ROCK,STEEL)
	frame(38,93,812,493,BASE,BLACK)
	for j in 60:
		var p := point(j)
		var x := p.x-40
		var y := p.y-40
		var c := Color("213942") if (j+j/10)%2==0 else Color("203640")
		box(x,y,79,79,c)
		box(x+1,y+1,77,2,c.lightened(0.055))
		box(x+1,y+76,77,3,c.darkened(0.14))
		var b:Array = bolted[j]
		box(x+9+b[0],y+12+b[1],5,2,c.lightened(0.04))
		box(x+23+b[0],y+28+b[1],9,2,c.darkened(0.09))
		if b[2]>0.76:
			for row in 3: box(x+55,y+9+row*4,14,2,c.darkened(0.17))
		for s in [-1,1]:
			box(p.x+32*s-1,p.y-33,3,3,Color("48606a"))
			box(p.x+32*s-1,p.y+31,3,3,Color("182d39"))
		spark(p,Color("324c54"),4)
	for x in [47,774]:
		for i in 5:
			box(x+14*i,89,9,5,HONEY if i%2==0 else BLACK)
			box(x+14*i,586,9,5,HONEY if i%2==0 else BLACK)
	for j in 12:
		var x := 142+j*54
		box(x,586,20,6,BLACK)
		box(x+3,587,14,2,MINT if (j+int(clock*5))%6==0 else BORDER)

func arrow(p:Vector2,dir:Vector2,c:Color):
	var n := dir.orthogonal()
	for j in 4:
		for s in [-1,1]:
			var q:Vector2 = p+dir*(j-2)*2+n*s*(3-j)*2
			box(q.x-1,q.y-1,3,3,c)

func belt(route:Array,ink:Color,offset:float,preview:=false):
	for j in range(1,route.size()):
		var a := point(route[j-1])
		var b := point(route[j])
		var d := a.direction_to(b)
		var side := d.orthogonal()
		if not preview:
			pix_line(a+Vector2(0,3),b+Vector2(0,3),29,BLACK)
			pix_line(a,b,26,STEEL)
			pix_line(a,b,22,BLACK)
		for k in 5:
			var p := a+d*(k*16+offset)
			if not preview:
				pix_line(p-side*8,p+side*8,3,Color("374551"))
			if k in [0,2,4] or preview:
				arrow(p,d,ink)
		if not preview and j>1:
			box(a.x-9,a.y-9,19,19,BASE)
			box(a.x-5,a.y-5,11,11,BORDER)
			box(a.x-2,a.y-2,5,5,ink)

func payload(route:Array,t:float,v:float):
	var phase := clampf(t,0.0,0.99999)*(route.size()-1)
	var j := floori(phase)
	var p := point(route[j]).lerp(point(route[j+1]),phase-j)
	var txt := C.fmt(v,2)
	var w := maxi(27,txt.length()*9+10)
	if txt.length()>7:
		txt = str(roundi(v/1000))+"k"
		w = 60
	frame(p.x-w/2,p.y-14,w,26,Color("eaa252"),BLACK)
	box(p.x-w/2+4,p.y-12,w-8,3,Color("ffdf8d"))
	label(p.x,p.y+4,txt,16,BLACK,mono,true,w-4)

func cog(p:Vector2,r:int,c:Color,phase:float):
	for j in 8:
		var pos := p+Vector2.from_angle(phase+j*TAU/8)*r
		box(pos.x-3,pos.y-3,6,6,c)
	box(p.x-r+1,p.y-r+4,r*2-2,r*2-8,c)
	box(p.x-r+4,p.y-r+1,r*2-8,r*2-2,c)
	box(p.x-4,p.y-4,8,8,BASE)
	box(p.x-2,p.y-2,4,4,STEEL)

func machine(p:Vector2,k:String,mode:int,active:=false,hot:=false,blocked:=false,miniature:=false):
	var light := accent(k)
	var x := p.x-30
	var y := p.y-30
	var case := light.darkened(0.35)
	var metal := Color("3c5664")
	if not miniature:
		box(x-2,y+5,66,61,Color("101c25"))
		frame(x-3,y-1,66,63,metal,ROSE if blocked else (TEXT if hot else BLACK))
		for s in [0,1]:
			box(x+52*s,y+1,8,56,BASE)
			for j in 4: box(x+52*s,y+7+12*j,8,5,STEEL)
		box(x+6,y,48,53,case)
		box(x+8,y,44,4,light)
		box(x+6,y+5,48,22,BASE)
	else:
		box(x+7,y+3,46,26,BASE)
		box(x+5,y+5,50,24,BASE)
		box(x+7,y+26,46,4,case)
	var core := y+16
	var lit := TEXT if active else light
	match k:
		"mine":
			for j in 3:
				var py := core-12-5*(j%2)
				box(x+12+j*13,py,11,26,BRASS_DARK)
				box(x+12+j*13,py,11,4,HONEY)
				box(x+14+j*13,py+5,3,14,PEACH)
				if not miniature:
					var f := fmod(clock*0.68+j*0.33,1.0)
					box(x+15+j*13+sin(7*f)*6,py-f*25,6+f*6,7+f*4,Color(STEEL,0.55*(1-f)))
			box(x+9,core,42,10,case)
			for q in 5: box(x+13+q*7,core+2,4,6,lit)
		"ship","north","south","rival":
			box(x+10,core-9,40,20,case)
			box(x+12,core-7,36,16,BLACK)
			for j in 4: box(x+15,core-6+j*4,30,2,STEEL)
			box(x+16,core-13,28,5,lit)
			arrow(Vector2(x+30,core+1),Vector2.DOWN,light)
		"scale","mix":
			cog(Vector2(x+22,core),9,light,clock*1.1)
			cog(Vector2(x+41,core+1),7,STEEL,-clock*1.2)
		"shift","sum","gap":
			for j in 3:
				var h := 6+5*(j if k!="gap" else 2-j)
				box(x+13+12*j,core+9-h,9,h,case)
				box(x+13+12*j,core+8-h,9,3,lit)
		"delay","inverse":
			box(x+15,core-10,30,21,metal)
			for j in 4:
				box(x+18,core-8+j*5,24,3,light if j<=int(clock*4)%4 else BASE)
		"strike":
			for i in 6:
				box(x+12+i*6,core-10,3,21,light)
			box(x+11,core-8+int(clock*22)%14,38,4,STEEL)
		"wave":
			for j in 18:
				box(x+11+j*2,core+sin(j*0.55+clock*3)*7,3,4,lit)
		"plan","odds":
			for s in [0,1]:
				box(x+11+s*21,core-8,17,17,MINT if s==0 else ROSE)
				box(x+16+s*21,core-4,7,9,BLACK)
				box(x+18+s*21,core-2,3,3,TEXT)
	if not miniature:
		frame(x+3,y+29,54,24,BLACK,case)
		label(x+30,y+47,C.symbol(k,mode),17,lit,mono,true,49)
		for s in [0,1,2]: box(x+15+s*11,y+55,8,3,lit if active else BASE)
		if hot: box(x+9,y-4,42,3,TEXT)

const BRASS_DARK = Color("7c422c")

func drone(p:Vector2,phase:float):
	p.y += sin(phase*3)*3
	box(p.x-15,p.y+17,30,4,Color("111c265f"))
	box(p.x-10,p.y-7,20,16,BLACK)
	box(p.x-13,p.y-3,26,9,BLACK)
	box(p.x-9,p.y-6,18,4,HONEY)
	box(p.x-7,p.y-1,14,6,BASE)
	box(p.x-5,p.y,4,4,MINT)
	box(p.x+2,p.y,4,4,MINT)
	box(p.x-8,p.y+6,16,3,PEACH)
	box(p.x-1,p.y-12,2,5,STEEL)
	box(p.x-10,p.y-12,20,2,MUTED)
	box(p.x-4,p.y+10,8,3,BLUE)
