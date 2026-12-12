extends Node2D
const World = preload("res://world.gd")
const Walker = preload("res://walker.gd")
const Backdrop = preload("res://sky.gd")
const INK := Color("0b1325")
const DEEP := Color("13223a")
const PALE := Color("fff3d4")
const GOLD := Color("ffcd69")
const HONEY := Color("e48242")
const ROSE := Color("ff827d")
const PETAL := Color("ffa4e1")
const JADE := Color("80f2ca")
const AQUA := Color("5ddcfe")
const LEAF := Color("b0ed71")
const DIM := Color("adc3cc")
const BRASS := Color("ad663d")
const CENTRE := Vector2(640,360)
var h:Walker
var room:World
var time := 0.0
var seasons := {}
var season := 0
var bloom:Texture2D
var dust := []
var motes := []
var rng := RandomNumberGenerator.new()
var heavy := SystemFont.new()
var regular := SystemFont.new()
var mono := SystemFont.new()

func setup():
	heavy.font_names = PackedStringArray(["Segoe UI","DejaVu Sans"])
	regular.font_names = heavy.font_names
	heavy.font_weight = 780
	mono.font_names = PackedStringArray(["Consolas","DejaVu Sans Mono"])
	mono.font_weight = 700
	var image := Image.create_empty(96,96,false,Image.FORMAT_RGBA8)
	for y in 96:
		for x in 96:
			image.set_pixel(x,y,Color(1,1,1,pow(maxf(0,1.0-Vector2(x-48,y-48).length()/48.0),2.25)))
	bloom = ImageTexture.create_from_image(image)
	rng.seed = 512
	for i in 53: motes.append(Vector2(rng.randf()*1280,rng.randf()*720))

func change_sky():
	season = mini(4,room.id/3)
	if not seasons.has(season): seasons[season] = Backdrop.new().build(season)

func box(x:float,y:float,w:float,height:float,c:Color):
	if w>0 and height>0: draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(height)),c)

func plate(x:float,y:float,w:float,height:float,c:Color,border:=Color("43606c")):
	box(x+4,y,w-8,height,border)
	box(x,y+4,w,height-8,border)
	box(x+5,y+2,w-10,height-4,c)
	box(x+2,y+5,w-4,height-10,c)

func glow(p:Vector2,r:float,c:Color):
	draw_texture_rect(bloom,Rect2(p-Vector2.ONE*r,Vector2.ONE*2*r),false,c)

func text(x:float,y:float,s:String,sz:int,ink:Color=PALE,center:=false,font:Font=heavy,limit:=0.0):
	while limit>0 and sz>11 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>limit: sz -= 1
	if center: x -= font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*0.5
	var p := Vector2(roundf(x),roundf(y))
	draw_string(font,p+Vector2(1,2),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,INK)
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,ink)

func glint(p:Vector2,r:float,c:Color):
	box(p.x-r,p.y-1,2*r+1,3,c)
	box(p.x-1,p.y-r,3,2*r+1,c)
	box(p.x-1,p.y-1,3,3,PALE)

func burst(p:Vector2,c:Color,count:=12):
	for i in count:
		var v := Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(42,223)-Vector2(0,53)
		dust.append([p,v,rng.randf_range(0.35,0.84),c])

func drift(dt:float):
	for j in range(dust.size()-1,-1,-1):
		var a:Array = dust[j]
		a[0] += a[1]*dt
		a[1].y += dt*257
		a[2] -= dt
		if a[2]<=0: dust.remove_at(j)

func mix_amount() -> float:
	var t := 1-h.morph/Walker.DURATION
	return t*t*(3-2*t)

func point(i:int) -> Vector2:
	var target := h.location(i)-h.camera
	if h.morph>0:
		var old := room.pos(i,h.previous_line,h.previous_angle)-h.old_camera
		target = old.lerp(target,mix_amount())
	return CENTRE+target

func player_pos() -> Vector2:
	if h.morph>0: return CENTRE+(h.before-h.old_camera).lerp(h.pos-h.camera,mix_amount())
	return CENTRE+h.pos-h.camera

func scenery():
	var cam := h.old_camera.lerp(h.camera,mix_amount()) if h.morph>0 else h.camera
	var x := 32.0+25.0*sin(cam.x/682.0)
	draw_texture_rect(seasons[season],Rect2(-x,0,1344,720),false)
	box(0,0,1280,720,Color("0711243a"))
	for i in motes.size():
		var p:Vector2 = motes[i]
		var at := Vector2(fposmod(p.x+29*sin(time*0.39+i)-cam.x*0.11,1280),fposmod(p.y-time*(5+i%10)-cam.y*0.15,720))
		var ink := Color(PALE,0.45+0.38*sin(time*1.52+i))
		if i%6==0: glow(at,16,Color(GOLD,0.45))
		box(at.x,at.y,3,3,ink)

func rail(a:Vector2,b:Vector2,c:Color,thick:float):
	if (a.x<-100 and b.x<-100) or (a.x>1380 and b.x>1380): return
	draw_line(a.round(),b.round(),c,thick)

func thread(angle:int,alpha:float):
	if alpha<=0: return
	var order:Array = room.orders[angle]
	var y := 17
	for j in range(1,order.size()):
		var i:int = order[j-1]
		var k:int = order[j]
		var a := point(i)+Vector2(0,y)
		var b := point(k)+Vector2(0,y)
		if a.x<-100 and b.x<-100 or a.x>1380 and b.x>1380: continue
		var active:bool = h.tile in [i,k]
		var col := GOLD if active else JADE
		rail(a,b,Color(INK,0.84*alpha),8)
		rail(a,b,Color(col,(0.95 if active else 0.68)*alpha),3)
		var t := fposmod(time*0.44+0.33*(j%3),1.0)
		var dot := a.lerp(b,t)
		box(dot.x-3,dot.y-3,6,6,Color(col,alpha))
	for i in order:
		if i in room.tiles: continue
		var p := point(i)+Vector2(0,y)
		box(p.x-7,p.y-7,14,14,Color(INK,alpha))
		box(p.x-4,p.y-4,8,8,Color(Color("83b9b4"),alpha))
		box(p.x-2,p.y-2,4,4,Color(DEEP,alpha))

func arch(p:Vector2,lit:bool):
	var x := p.x
	var y := p.y
	var trim := GOLD if lit else Color("779497")
	glow(p-Vector2(0,39),120,Color(GOLD,0.6 if lit else 0.0))
	for j in 9:
		var wide := 5+j*4
		box(x-wide,y-101+j*4,wide*2,101-j*4,INK)
		box(x-wide+3,y-97+j*4,wide*2-6,97-j*4,BRASS if lit else Color("466379"))
	if lit:
		for j in 7:
			var wide := 22-j*3
			box(x-wide,y-67-j*3,wide*2,67+j*3,GOLD.lerp(PALE,j/6.0))
		for j in 8: glint(Vector2(x+sin(j*26)*19,y-fposmod(time*35+9*j,66)),3,GOLD)
	else:
		box(x-24,y-73,48,73,INK)
		for j in 5: box(x-21+j*9,y-67,6,67,DEEP)
	for s in [-1,1]:
		var px:float = x+s*32
		box(px-9,y-69,18,69,INK)
		box(px-6,y-68,12,68,Color("394465"))
		box(px-5,y-63,3,60,trim)
		for j in [0,48,59]:
			box(px-11,y-70+j,22,10,INK)
			box(px-9,y-68+j,18,5,trim)
		for j in 8: box(x+s*j*5-3,y-100+4*j,7,5,trim)
	glint(p-Vector2(0,85),9,trim)
	if not lit:
		for j in room.moths.size():
			var tx := x+(j-(room.moths.size()-1)*0.5)*12
			box(tx-4,y-56,8,8,GOLD if h.bits & (1<<j) else Color("536384"))

func dial(p:Vector2,scale_factor:=1.0):
	var hub := p-Vector2(0,50)*scale_factor
	var r := 26.0*scale_factor
	for j in 8:
		var dir := Vector2.from_angle(j*PI/4)
		rail(hub+dir*(r-5),hub+dir*(r+6),INK,12*scale_factor)
		rail(hub+dir*(r-5),hub+dir*(r+3),HONEY,7*scale_factor)
	draw_circle(hub,r,INK)
	draw_circle(hub,r-4,GOLD)
	draw_circle(hub,r-7,DEEP)
	var angle := h.angle*PI*0.5
	if h.morph>0 and h.previous_angle!=h.angle: angle -= (1-mix_amount())*PI*0.5
	var v := Vector2.UP.rotated(angle)
	rail(hub,hub+v*15,ROSE,6)
	rail(hub,hub-v*10,JADE,5)
	glint(hub,4,GOLD)

func bug(p:Vector2,small:=false):
	var wing := sin(time*11)
	if not small: glow(p,64,Color(GOLD,0.84))
	for s in [-1,1]:
		var dy := -8+wing*4
		box(p.x+8*s-6,p.y+dy-5,12,11,HONEY)
		box(p.x+10*s-4,p.y+dy-4,8,8,GOLD)
		box(p.x+13*s-3,p.y+dy-6,6,6,PALE)
		box(p.x+6*s-3,p.y+2,7,5,GOLD)
		box(p.x+4*s-1,p.y-10,2,5,INK)
	box(p.x-3,p.y-5,6,12,INK)
	box(p.x-2,p.y-4,4,9,PALE)

func blossom(p:Vector2,small:=false):
	if not small: glow(p,50,Color(PETAL,0.72))
	for i in 5:
		var v := p+Vector2.from_angle(i*TAU/5-PI/2)*8
		box(v.x-6,v.y-5,12,11,Color("8b447d"))
		box(v.x-4,v.y-5,9,8,PETAL)
		box(v.x-3,v.y-5,4,3,PALE)
	box(p.x-4,p.y-4,8,8,HONEY)
	box(p.x-3,p.y-4,6,6,GOLD)
