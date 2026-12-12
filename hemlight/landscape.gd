extends "res://pixels.gd"

var scenery:ImageTexture
var tint:Color
var leaf:Color
var background:Image

func stamp(x:int,y:int,w:int,h:int,c:Color):
	var r := Rect2i(x,y,w,h).intersection(Rect2i(0,0,480,270))
	if r.has_area(): background.fill_rect(r,c)

func build_scenery(data:Dictionary,index:int):
	tint = Color(data.sky)
	leaf = Color(data.hue)
	var random := RandomNumberGenerator.new()
	random.seed = index+233
	background = Image.create_empty(480,270,false,Image.FORMAT_RGBA8)
	var sun := Vector2(338 if index%2==0 else 126,74)
	for y in 270:
		var col := Color("0d0e26").lerp(tint,smoothstep(0,202,y))
		for x in 480:
			var r := Vector2(x,y).distance_to(sun)
			var v := floorf(maxf(0,1.0-r/106)*13)/13
			var c := col.lerp(leaf,0.42*v*v)
			if r<29: c = IVORY.lerp(leaf,0.25+0.20*sin(y/4.0))
			elif r<31 or (r<37 and r>36): c = c.lerp(IVORY,0.27)
			background.set_pixel(x,y,c)
	for j in 145:
		var x := random.randi_range(0,480)
		var y := random.randi_range(0,149)
		stamp(x,y,1,1,LILAC if j%5 else IVORY)
	for j in 36:
		var x := random.randi_range(-40,470)
		var y := random.randi_range(62,157)
		var c := tint.lerp(leaf,random.randf_range(0.06,0.48))
		for k in 6:
			stamp(x+random.randi_range(-20,25),y+random.randi_range(0,5),random.randi_range(6,47),1,c)
	for layer in 3:
		var c := tint.lerp(INK,0.34+layer*0.23)
		for j in 19:
			var x := random.randi_range(-14,470)
			var y := random.randi_range(82,160)+layer*32
			var w := random.randi_range(5,16)+layer*3
			stamp(x-w,y,w*2,260,c)
			stamp(x-w-2,y,w*2+4,3,c)
			stamp(x,y-2*w-12,1,26,c)
			for k in w:
				stamp(x-k,y-w*2+2*k,k*2+1,2,c)
			for k in 3:
				stamp(x-5+k*5,y+5,2,7,c.lerp(GOLD,0.36 if random.randf()>0.68 else 0.1))
		for x in range(0,480,2):
			var low := int(170+layer*24+12*sin(x/28.0+index)+9*sin(x/16.0)+random.randf_range(0,4))
			stamp(x,low,2,120,c)
	for i in 2:
		var c := INK.lerp(tint,0.13+i*0.1)
		for j in 36:
			var x := random.randi_range(-8,480)
			var h := int(14+32*pow(absf(x-240)/240,3))+random.randi_range(-11,9)
			stamp(x,0,18,h,c)
			for k in 6:
				stamp(x+random.randi_range(0,14),h-4,5,random.randi_range(0,10),c)
			if j%2==0:
				stamp(x,h,1,27,c)
				for k in 6: stamp(x-2+k%2*2,h+k*4,3,3,c)
	for r in data.stone:
		masonry(r[0],r[1],r[2],r[3],random)
	scenery = ImageTexture.create_from_image(background)

func masonry(x:int,y:int,w:int,h:int,rng:RandomNumberGenerator):
	stamp(x,y,w,h,Color("090d20"))
	for j in range(5,h-2,9):
		for i in range(1,w-2,16):
			var u := maxi(1,i-(j/9)%2*7)
			var c := INK.lerp(tint,rng.randf_range(0.05,0.32))
			stamp(x+u,y+j,mini(15,w-u-1),mini(8,h-j-1),c)
			stamp(x+u,y+j,mini(14,w-u-1),1,c.lerp(leaf,0.08))
			stamp(x+u+2,y+j+2,2,1,INK)
	for i in range(0,w-2,20):
		stamp(x+i,y+4,17,2,tint.darkened(0.4))
		stamp(x+i+4,y+6,10,2,tint.darkened(0.55))
		stamp(x+i+7,y+8,4,3,INK)
	for i in range(0,w-1,2):
		var length := rng.randi_range(2,7)
		stamp(x+i,y,2,length,leaf.darkened(rng.randf_range(0.3,0.72)))
		stamp(x+i,y,2,2,leaf)
		if rng.randf()<0.34:
			stamp(x+i,y-rng.randi_range(2,5),1,5,leaf.darkened(0.28))
		if rng.randf()<0.09:
			stamp(x+i,y-4,2,2,GOLD)
		if rng.randf()<0.14:
			for j in rng.randi_range(2,8):
				stamp(x+i,y+3+j*3,1,4,leaf.darkened(0.65))
				stamp(x+i-2+j%2*2,y+5+j*3,3,2,leaf.darkened(0.52))
	stamp(x,y,w,1,leaf.lerp(IVORY,0.45))

func landscape(index:int):
	draw_texture(scenery,Vector2.ZERO)
	for j in 60:
		var p := Vector2(fposmod(j*113+clock*(j%4+1)*1.5,480),fposmod(j*37-clock*4,255))
		var alpha := (sin(j+clock*2)+1)*0.44
		box(p.x,p.y,1,1,Color(IVORY,alpha))
		if j%6==0: glow(p,GOLD,4)
	for x in [9,468,75+index*31%290]:
		var y:int = 37+(x*19)%53
		box(x,0,1,y,INK)
		box(x-3,y-2,7,10,INK)
		box(x-2,y,5,6,GOLD)
		box(x-1,y,2,5,IVORY)
		glow(Vector2(x,y+3),GOLD,16)
	if index==4:
		for j in 95:
			var x := (23*j)%480
			var y := fposmod(clock*155+j*43,270)
			box(x,y,1,5,Color(LILAC,0.32))
	for j in 8:
		var y := 260+j
		for x in range(0,480,4):
			var v := sin(x*0.1+clock*3+j)
			box(x,y+round(v*1.6),4,4,Color(tint.lerp(INK,j*0.11),0.82))

func arch(x:int,y:int,active:bool):
	var c := leaf if active else RED
	for i in 15:
		var dy := roundi(sqrt(225-i*i))
		for side in [-1,1]:
			box(x+i*side,y-23-dy,1,23+dy,INK)
			box(x+i*side,y-23-dy,1,4,tint)
			box(x+i*side,y-19-dy,1,1,c)
	for side in [-1,1]:
		box(x+side*13-2,y-22,5,22,tint)
		box(x+side*13-2,y-22,5,3,leaf)
		box(x+side*13-3,y-4,7,4,BRASS)
	jewel(Vector2(x,y-36),4,INK)
	jewel(Vector2(x,y-36),2,c)
	glow(Vector2(x,y-13),c,14)
	for i in 4:
		box(x-i,y-18+i,1,1,IVORY)
		box(x+i,y-18+i,1,1,IVORY)
	box(x,y-18,1,9,IVORY)

func bell(p:Vector2,large:bool):
	var x := p.x
	var y := p.y
	var n := 2 if large else 1
	box(x-1,y-22*n,2,12*n,BRASS)
	jewel(p+Vector2(0,-4*n),2*n,GOLD)
	for i in 10:
		var w := 2+i/3+int(i==9)*2
		box(x-w*n,y+(i-15)*n,w*2*n,n,BRASS)
		box(x-w*n,y+(i-15)*n,(2*w-2)*n,n,GOLD)
		box(x-w*n+n,y+(i-15)*n,n,n,IVORY)
	box(x-7*n,y-6*n,14*n,n,IVORY)
	glow(p+Vector2(0,-8*n),GOLD,11*n)

func fire(p:Vector2,active:bool):
	box(p.x-5,p.y-17,10,17,INK)
	box(p.x-9,p.y-20,18,4,BRASS)
	box(p.x-6,p.y-16,12,2,GOLD)
	jewel(p+Vector2(0,-8),3,GOLD if active else DIM)
	for j in 3:
		var a := p+Vector2(round(sin(clock*4+j)*2),-26-j*3)
		jewel(a,7-j*2,[RED,GOLD,IVORY][j] if active else DIM.darkened(0.12*j))
	if active: glow(p+Vector2(0,-26),GOLD,26)


func sky_swimmer(p:Vector2):
	p = p.round()
	var fin := roundi(sin(clock*2)*4)
	var deep := Color("244165")
	glow(p,TEAL,40)
	for i in 36:
		var x := p.x+i*2-36
		var sway := sin(i*0.16+clock*2)
		var y := p.y+roundi(sway*maxi(0,16-i)*0.46)
		var h:float = roundi(13*sqrt(maxf(0,1-pow((i-24)/12.0,2)))) if i>23 else 3+i*0.43
		box(x,y-h,2,h*2,deep)
		box(x,y-h,2,2,TEAL)
		box(x,y+h-4,2,4,leaf)
		if i%4==0: box(x,y-h+4,2,2,IVORY)
		if i<8:
			for side in [-1,1]:
				box(x,y+side*(8-i+fin/2)-1,2,4,TEAL)
	jewel(p+Vector2(22,0),3,INK)
	jewel(p+Vector2(23,-1),1,IVORY)
	for j in 10:
		box(p.x+6-j,p.y+6+j,11-j,2,deep)
	for i in 13:
		var t := fposmod(clock+i*0.431,2)
		jewel(p+Vector2(-39-17*t,sin(i*13+t)*12),1,Color(IVORY,1-t/2))


