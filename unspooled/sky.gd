extends RefCounted
# Small pixel painting made once per season. Horizon, towers, mist, treetops
# and foreground branches are rasterized on a 448 by 240 canvas.
const W := 448
const H := 240
var canvas := Image.create_empty(W,H,false,Image.FORMAT_RGBA8)
var rng := RandomNumberGenerator.new()
var season := 0
const SKIES = [
	["09152f","234361","479195","82b79d","224259","142e43","0d2135","3b7470","70cf99"],
	["201737","493263","a35a72","efa970","573856","321f43","1e1833","975064","f98c6c"],
	["141233","363065","5765a0","e29b95","393661","201e48","101735","55529a","93a6f8"],
	["091931","194261","28718a","d6be83","244461","112d47","07182b","377178","f1bc64"],
	["241031","552443","ae5461","f5be79","673351","3a2040","211530","914c70","ffc682"]]
var c := []

func r(a:int,b:int) -> int: return rng.randi_range(a,b)

func rect(x:int,y:int,w:int,h:int,ink:Color):
	if w<=0 or h<=0: return
	var clip := Rect2i(x,y,w,h).intersection(Rect2i(0,0,W,H))
	if clip.has_area(): canvas.fill_rect(clip,ink)

func oval(x:int,y:int,w:int,h:int,ink:Color):
	for j in range(-h,h+1):
		var length := roundi(w*sqrt(maxf(0,1.0-float(j*j)/(h*h))))
		rect(x-length,y+j,length*2+1,1,ink)

func tree(x:int,y:int,size:int,ink:Color):
	rect(x,y-size,1,size,ink)
	for j in range(2,size-1):
		var d := floori(j*0.17*(0.6+fmod(j,5.0)/10.0))
		rect(x-d,y-size+j,d*2+1,1,ink)

func terrace(x:int,y:int,wide:int,ink:Color):
	rect(x,y,wide,181-y,ink)
	for j in wide:
		if r(1,3)==1: rect(x+j,y-r(1,3),1,4,ink)
	for j in range(0,wide,9):
		tree(x+j,y+1,r(6,25),ink)

func build(index:int) -> Texture2D:
	season = index
	rng.seed = 1325+index
	for tint in SKIES[index]: c.append(Color(tint))
	for y in H:
		var j := mini(2,floori(y/58.0))
		rect(0,y,W,1,c[j].lerp(c[j+1],clampf(float(y-j*58)/58.0,0,1)))
	for j in 145:
		var x := r(6,440)
		var y := r(6,111)
		var ink:Color = canvas.get_pixel(x,y).lerp(Color("ffe7ba"),rng.randf_range(0.15,0.64))
		rect(x,y,1,1,ink)
		if j%19==0:
			rect(x-1,y,3,1,ink)
			rect(x,y-1,1,3,ink)
	var mx := [292,156,288,256,219][index] as int
	var my := 59
	for y in range(my-58,my+59):
		for x in range(mx-58,mx+59):
			var t := maxf(0,1.0-Vector2(x-mx,y-my).length()/58.0)
			canvas.set_pixel(x,y,canvas.get_pixel(x,y).lerp(Color("ffe6a3"),t*t*0.92))
	oval(mx,my,20,20,Color("eedaa4"))
	oval(mx-1,my-2,18,18,Color("fff1c0"))
	oval(mx-5,my+5,4,3,Color("f4e3b1"))
	oval(mx+4,my+8,2,2,Color("f4e3b1"))
	for j in 34:
		var x := r(0,W)
		var y := r(48,142)
		if abs(x-mx)<47 and y<my+8: continue
		var ink:Color = canvas.get_pixel(mini(x,W-1),y).lerp(c[3],0.26)
		for p in 4:
			oval(x+r(-14,12),y-r(0,4),r(8,28),r(1,5),ink)
		rect(x-41,y+3,r(53,99),1,ink)
	for layer in 2:
		var ink:Color = c[4].lerp(c[2],0.63 if layer==0 else 0.38)
		for x in W:
			var y := roundi(133+layer*16+12*sin(x*0.057+3*layer)+8*cos(x*0.021+layer)+3*sin(x*0.12))+r(-2,1)
			rect(x,y,1,182-y,ink)
			if r(0,4)==1: tree(x,y+3,r(3,14),ink)
	# Aqueduct and distant bell towers.
	var fog:Color = c[4].lerp(c[2],0.2)
	for x in range(5,W,38):
		rect(x,130,38,5,fog)
		rect(x,130,7,52,fog)
		for j in 9:
			rect(x+6,134+j,10-j,1,fog)
			rect(x+29+j,134+j,10-j,1,fog)
		if x in [81,119,309,347]:
			var y := r(75,109)
			rect(x-6,y,19,132-y,fog)
			rect(x-8,y+5,23,2,fog)
			for j in 14: rect(x+3-j,y-14+j,1+2*j,1,fog)
			rect(x+3,y-20,1,16,fog)
			rect(x+4,y-20,6,3,c[7])
			for j in range(y+10,128,8):
				for u in 3: rect(x-3+u*5,j,2,4,c[3] if r(0,2)==1 else c[4])
	for j in 7:
		var x := r(0,375)
		terrace(x,r(148,168),r(17,54),c[4])
	for j in 4:
		terrace(-6,r(112,172),r(32,86),c[5])
		terrace(r(368,425),r(118,163),100,c[5])
	for y in range(180,H):
		var depth := (y-180)/60.0
		for x in W:
			var v := canvas.get_pixel(clampi(x+r(-2,2),0,W-1),359-y)
			canvas.set_pixel(x,y,v.lerp(c[5],0.35+0.58*depth))
		for j in 6:
			var x := r(0,440)
			rect(x,y,r(2,17),1,canvas.get_pixel(x,y).lerp(c[3],0.17))
		if r(0,3)!=0: rect(mx+r(-16,15),y,r(1,12),1,c[3].lerp(c[5],depth))
	for side in [0,1]:
		var dir:int = 1-2*side
		var sx:int = side*(W-1)
		for j in 78:
			var x := sx+dir*j
			var h := roundi(246-0.037*pow(maxf(0,44.0-j),2.0))+r(-4,1)
			rect(x,h,1,100,c[6])
			if j%10==0: tree(x,h,r(10,48),c[6])
		for j in 112:
			var x := sx+dir*j
			var y := roundi(1+80*exp(-j/24.0)+6*sin(j*0.12))
			rect(x,0,1,y,c[6])
			if j%2==0:
				oval(x,y,r(4,15),r(3,9),c[6])
				for u in 7:
					rect(x+r(-7,7),y+r(-5,5),r(1,4),r(1,2),c[7] if u==1 else c[5])
			if j%13==0 and j<95:
				var end := y+r(14,49)
				rect(x,y,1,end-y,c[6])
				for k in range(y+5,end,6):
					rect(x+r(-2,1),k,3,2,c[7])
				oval(x,end,2,3,c[8])
	for j in 95:
		oval(r(0,W),r(-8,1),r(2,9),r(3,9),c[6])
	return ImageTexture.create_from_image(canvas)
