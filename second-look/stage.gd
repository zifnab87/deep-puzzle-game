extends "res://displays.gd"
const Shift = preload("res://shifts.gd")
const RED = Color("c64349")
const BLUE = Color("427fba")
const SEA = Color("246971")
const WOOD = Color("9b5142")
const PLUM = Color("804c86")
const IVORY = Color("edd9a8")
const SILVER = Color("c2d0d5")
const TONES = [RED,BLUE,SEA,PLUM,WOOD]
var tray:Node3D
var props_on_tray := []
var current:Shift
var first:Shift
var visible_shift:Shift
var elapsed := 0.0
var cushion:Node3D
var top:Node3D
var plungers := []

func build(rules:Rules):
	game = rules
	first = rules.shift
	update(1,0,-1,Vector2.ZERO)

func update(dt:float,time:float,drag:int,delta:Vector2):
	if current!=game.shift:
		current = game.shift
		elapsed = 0.0
	var page := first if compare and game.solved else current
	if page!=visible_shift:
		visible_shift = page
		render_props(page)
	elapsed += dt
	var u := 1.0-exp(-15*dt)
	for pair in props_on_tray:
		var obj:Node3D = pair[0]
		var active:bool = pair[1]>=0 and not game.solved
		var lift := 0.0
		if active and (drag==pair[1] or hover==pair[1]): lift = -0.07 if drag==pair[1] else 0.072
		var bounce := 0.0
		if current.path.size()>0 and pair[1]==current.path.back(): bounce = 0.14*sin(minf(PI,elapsed*12))
		obj.position.y = lerpf(obj.position.y,1.14+lift+bounce,u)
	if cushion:
		var factor:float = [0.34,0.17,0.041][page.focus]
		var wave := sin(PI*minf(1,elapsed/1.48))
		var fall := factor*(wave+0.16*sin(elapsed*(8+page.focus*5))*exp(-1.5*elapsed))
		cushion.scale.y = maxf(0.25,1.0-fall*1.95)
		top.position.y = -fall
	if not plungers.is_empty():
		for i in plungers.size():
			var note:Node3D = plungers[i]
			note.position.y = 0.12 if int(elapsed/0.22)==i else 0.0

func render_props(page:Shift):
	if tray:
		remove_child(tray)
		tray.queue_free()
	cushion = null
	props_on_tray.clear()
	targets.clear()
	plungers.clear()
	tray = group(self)
	if page.focus!=-1:
		var sample := group(tray,Vector3(0,1.72,-0.55))
		sample.scale = Vector3.ONE*1.73
		sample.rotation.x = 0.14
		bed(sample,page.focus,true)
		var plate := plaque(tray,Vector3(0,3.54,-0.6),2.71,Shift.BEDS[page.focus]+"     $"+str(Shift.TAGS[page.focus]),0.16)
		plate.modulate = GOLD
	var count := page.objects.size()
	var gap:float = [0,0,3.11,2.18,1.68,1.34][count]
	var factor:float = [0,1.22,1.15,1.06,0.91,0.78][count]
	for i in count:
		var spec:Array = page.objects[i]
		var id:int = spec[4]
		var x := gap*(i-(count-1)*0.5)
		var rack := group(tray,Vector3(x,1.14,0))
		var b := group(rack)
		b.scale = Vector3.ONE*factor
		props_on_tray.append([rack,id])
		var title:String = spec[1]
		var sub:String = spec[2]
		var kind:String = spec[0]
		var arg:int = spec[3]
		var rating := page.focus!=-1
		var w := 1.48*factor
		if rating:
			rack.position.z = 0.74
			w = 1.52
		stand(b,0.76,id>=0)
		var thing := group(b,Vector3(0,0.37,0))
		if rating: thing.position.y = 0.224
		var paint:Color = TONES[(i+game.index)%TONES.size()]
		model(thing,kind,arg,paint)
		var label := group(b,Vector3(0,0.323,0.772))
		label.rotation.x = -0.2
		box(label,Vector3.ZERO,Vector3(1.476,0.53,0.058),GOLD if id>=0 else BRASS,"metal")
		box(label,Vector3(0,0,0.036),Vector3(1.433,0.49,0.025),INK,"lit")
		var title_sz := minf(0.158,1.57/maxf(1,title.length()))
		var sub_sz := minf(0.136,1.62/maxf(1,sub.length()))
		tag(label,Vector3(0,0.103,0.06),title,title_sz,CREAM if id>=0 else SILVER)
		tag(label,Vector3(0,-0.112,0.06),sub,sub_sz,JADE if id>=0 else GOLD)
		if game.solved and compare and not game.state.is_empty() and id==game.state[0]:
			torus(b,Vector3(0,0.204,0),0.777,0.024,JADE,false,"lit")
			plaque(b,Vector3(0,1.99,0.12),1.24,"First pick",0.125)
		if id>=0:
			var h := 1.13 if rating else 2.18*factor
			zone(id,rack,Vector3(0,h*0.49,0.34),w*1.07,h+0.11,title+"   ·   "+sub)
			zone(id,label,Vector3(0,0,0.05),1.49,0.56,title+"   ·   "+sub)

func bed(p:Node3D,i:int,large:=false):
	var c:Color = [PLUM,SEA,WOOD][i]
	var thickness:float = [0.53,0.405,0.26][i]
	for s in [-1,1]:
		for t in [-1,1]:
			box(p,Vector3(0.54*s,0.169,0.61*t),Vector3(0.09,0.34,0.09),BRASS,"metal")
	box(p,Vector3(0,0.32,0),Vector3(1.31,0.17,1.51),WOOD)
	box(p,Vector3(0,0.795,-0.717),Vector3(1.32,1.06,0.117),c,"silk")
	for s in [-1,1]:
		drum(p,Vector3(0.656*s,0.88,-0.717),0.032,0.96,GOLD,"metal")
		bulb(p,Vector3(0.656*s,1.38,-0.717),Vector3.ONE*0.069,GOLD,"metal")
	for j in 6:
		box(p,Vector3((j-2.5)*0.195,1.155,-0.636),Vector3(0.181,0.265,0.055),c.lightened(0.16))
	var pad := group(p,Vector3(0,0.405,0))
	box(pad,Vector3(0,thickness*0.5,0),Vector3(1.27,thickness,1.455),CREAM)
	box(pad,Vector3(0,thickness*0.65,0),Vector3(1.28,0.024,1.468),GOLD)
	var quilt := group(p)
	box(quilt,Vector3(0,thickness+0.462,0.244),Vector3(1.3,0.138,1.013),c,"silk")
	for j in 5: box(quilt,Vector3((j-2)*0.255,thickness+0.536,0.245),Vector3(0.009,0.012,1.006),GOLD)
	for s in [-1,1]:
		bulb(quilt,Vector3(s*0.307,thickness+0.488,-0.436),Vector3(0.303,0.115,0.234),CREAM)
	if large:
		cushion = pad
		top = quilt

func vessel(p:Node3D,kind:String,v:int,c:Color):
	if kind=="cup" or kind=="corn":
		var h:float = 0.94 if kind=="corn" else [0.91,1.175,1.398][v]
		var color:Color = (RED if v!=1 else SEA) if kind=="corn" else [BLUE,RED,SEA][v]
		drum(p,Vector3(0,h*0.5,0),0.355,h,IVORY,"silk",1.33)
		for j in 10:
			var lip := group(p)
			lip.rotation.y = TAU*j/10
			var strip := box(lip,Vector3(0,h*0.5,0.413),Vector3(0.139,h,0.025),color)
			strip.rotation.x = atan(0.116/h)
		drum(p,Vector3(0,h,0),0.508,0.067,CREAM)
		if kind=="cup":
			drum(p,Vector3(0,h+0.046,0),0.452,0.059,IVORY)
			var straw := drum(p,Vector3(0.07,h+0.242,0),0.041,0.51,color)
			straw.rotation.z = -0.242
		else:
			var kernels := 8 if v<2 else v-2
			for j in kernels:
				var a := j*2.4
				var r := sqrt(float(j)/kernels)*0.416
				bulb(p,Vector3(cos(a)*r,h+0.214-r*0.4,sin(a)*r),Vector3.ONE*(0.102+0.015*(j%3)),IVORY if j%2==0 else PALE)
	elif kind=="tea":
		drum(p,Vector3(0,0.58,0),0.406,0.73,CREAM,"silk",1.21)
		drum(p,Vector3(0,0.95,0),0.456,0.025,SEA if v==0 else PLUM)
		torus(p,Vector3(0.48,0.6,0),0.205,0.064,IVORY)
		drum(p,Vector3(0,0.23,0),0.643,0.066,GOLD,"metal")
	elif kind=="scoop":
		var bowl := group(p,Vector3(-0.175,0.684,0))
		bowl.rotation.z = 0.86
		bulb(bowl,Vector3.ZERO,Vector3(0.34,0.302,0.26),GOLD,"metal")
		drum(bowl,Vector3(0,0.21,0),0.295,0.019,IVORY)
		box(bowl,Vector3(0.55,0,0),Vector3(0.75,0.124,0.16),WOOD)
		for j in v:
			bulb(bowl,Vector3((j%3-1)*0.128,0.29+0.097*floori(j/3.0),0),Vector3.ONE*0.085,PALE)
	elif kind=="flask":
		box(p,Vector3(0,0.83,0),Vector3(0.86,1.36,0.49),SILVER,"metal")
		box(p,Vector3(0,0.83,0.25),Vector3(0.69,1.16,0.038),INK)
		box(p,Vector3(0,0.259+v*0.00565,0.28),Vector3(0.67,0.016+v*0.0113,0.033),JADE,"lit")
		for j in 11: box(p,Vector3(0.231,0.27+j*0.111,0.301),Vector3(0.176,0.014,0.012),GOLD)
	elif kind=="cake" or kind=="plate":
		drum(p,Vector3(0,0.275,0),0.64,0.097,CREAM,"silk")
		for j in v: drum(p,Vector3(0,0.377+0.127*j,0),0.479,0.123,IVORY if j%2==0 else WOOD)
		if v>0: bulb(p,Vector3(0,0.384+0.13*v,0),Vector3.ONE*0.096,RED)

func robot(p:Node3D,v:int):
	var c := GOLD if v==0 else SILVER
	drum(p,Vector3(0,0.49,0),0.308,0.564,SEA if v==0 else WOOD,"silk",1.1)
	box(p,Vector3(0,1.05,0),Vector3(0.85,0.567,0.61),c,"metal")
	box(p,Vector3(0,1.059,0.321),Vector3(0.74,0.28,0.053),INK)
	for s in [-1,1]:
		coin(p,Vector3(s*0.166,1.08,0.355),0.072,0.021,JADE,"lit")
		bulb(p,Vector3(s*0.46,0.622,0),Vector3(0.123,0.218,0.166),c,"metal")
		bulb(p,Vector3(s*0.46,1.04,0),Vector3(0.062,0.126,0.11),c)
	drum(p,Vector3(0,1.407,0),0.023,0.172,BRASS)
	bulb(p,Vector3(0,1.522,0),Vector3.ONE*0.081,c,"metal")
	if v==1:
		for j in 3: bar(p,Vector3(-0.11,0.44+0.09*j,0.335),Vector3(0.046,0.53+0.09*j,0.335),0.024,IVORY)
	else: torus(p,Vector3(0,0.555,0.347),0.114,0.028,GOLD)

func model(p:Node3D,kind:String,v:int,c:Color):
	var mid := Vector3(0,0.84,0)
	match kind:
		"bed":
			p.rotation.y = -0.22
			bed(p,v)
		"cup","corn","scoop","tea","cake","plate","flask": vessel(p,kind,v,c)
		"bot": robot(p,v)
		"rating":
			for j in v+1:
				var seal := box(p,Vector3((j-v*0.5)*0.322,0.407,0),Vector3(0.188,0.188,0.063),GOLD,"metal")
				seal.rotation.z = PI/4
		"train":
			p.rotation.y = -0.41
			for i in 2:
				box(p,Vector3(0,0.184,i*0.44-0.22),Vector3(1.38,0.079,0.049),SILVER)
			box(p,Vector3(0,0.55,0),Vector3(1.22,0.218,0.63),RED if v==0 else BLUE)
			box(p,Vector3(-0.3,1,0),Vector3(0.55,0.805,0.622),WOOD)
			box(p,Vector3(-0.3,1.065,0.318),Vector3(0.37,0.328,0.025),PALE,"lit")
			box(p,Vector3(-0.3,1.433,0),Vector3(0.713,0.091,0.713),INK)
			drum(p,Vector3(0.276,0.81,0),0.249,0.625,SEA,"metal").rotation.z = PI/2
			drum(p,Vector3(0.415,1.145,0),0.074,0.244,BRASS,"metal",1.58)
			for j in 3:
				coin(p,Vector3((j-1)*0.409,0.409,0.331),0.19,0.081,INK)
				coin(p,Vector3((j-1)*0.409,0.409,0.379),0.095,0.026,GOLD,"metal")
		"radio":
			box(p,mid,Vector3(1.15,0.862,0.51),c)
			bar(p,Vector3(0.35,1.263,0),Vector3(0.62,1.75,0),0.025,GOLD)
			coin(p,Vector3(-0.211,0.825,0.267),0.287,0.051,INK)
			torus(p,Vector3(-0.211,0.825,0.305),0.264,0.02,GOLD)
			for i in 2: coin(p,Vector3(0.336,0.653+0.342*i,0.283),0.104,0.131,GOLD if v==0 else JADE)
		"record","reel","clock","wheel","coin","seal":
			var paint := c
			if kind=="coin": paint = RED if v==0 else BLUE
			if kind=="reel": paint = SILVER if v==0 else JADE
			if kind=="clock": paint = IVORY if v==0 else INK
			if kind=="record": paint = INK
			if kind=="seal": paint = TONES[v]
			coin(p,mid,0.574,0.161,paint,"silk")
			torus(p,mid+Vector3(0,0,0.082),0.537,0.027,GOLD)
			for j in 12:
				var a := j*TAU/12
				var r := Vector3(cos(a),sin(a),0)
				var pivot := mid+Vector3(0,0,0.104)
				if kind=="reel" and j%2==0: coin(p,pivot+r*0.35,0.107,0.029,INK)
				if kind=="clock": bar(p,pivot+r*0.42,pivot+r*0.47,0.018,BRASS)
				if kind=="wheel" and j%3==0:
					bar(p,pivot,pivot+r*0.53,0.029,GOLD)
					coin(p,pivot+Vector3(cos(a+PI/4),sin(a+PI/4),0)*0.32,0.148,0.041,JADE if j/3<v else RED,"lit")
				if kind=="seal": bar(p,pivot+r*0.225,pivot+r*0.433,0.026,PALE)
			if kind=="clock":
				var centre := mid+Vector3(0,0,0.121)
				bar(p,centre,centre+Vector3(0.286,0.128,0),0.048,WOOD)
				bar(p,centre,centre+Vector3(0,0.381,0),0.038,RED)
			if kind=="coin": tag(p,mid+Vector3(0,0,0.116),"R" if v==0 else "B",0.344,CREAM)
			if kind=="record":
				for k in 5: torus(p,mid+Vector3(0,0,0.091),0.258+k*0.052,0.006,SEA)
				coin(p,mid+Vector3(0,0,0.106),0.174,0.029,TONES[v],"lit")
			coin(p,mid+Vector3(0,0,0.104),0.084 if kind!="coin" else 0.001,0.035,GOLD,"metal")
		"lamp","bell":
			drum(p,Vector3(0,0.248,0),0.471,0.158,BRASS,"metal",0.8)
			drum(p,Vector3(0,0.573,0),0.084,0.639,GOLD,"metal")
			if kind=="lamp":
				drum(p,Vector3(0,1.004,0),0.561,0.699,PALE if v else SEA,"lit" if v else "",0.53)
			else:
				bulb(p,Vector3(0,0.729,0),Vector3(0.515,0.44,0.515),GOLD,"metal")
				drum(p,Vector3(0,0.661,0),0.564,0.073,BRASS,"metal")
				drum(p,Vector3(0,1.23,0),0.127,0.134,RED,"silk")
			if v: haze(p,mid+Vector3(0,0,0.563),1.75,1.62,Color("ffc74576"))
		"switch","tool":
			var handle := group(p,mid)
			handle.rotation.z = -0.48 if v==1 else 0.48
			drum(handle,Vector3.ZERO,0.069,1.156,WOOD)
			if kind=="switch": bulb(handle,Vector3(0,0.46,0),Vector3.ONE*0.19,RED)
			elif v==0: box(handle,Vector3(0,0.447,0),Vector3(0.779,0.309,0.372),SILVER,"metal")
			elif v==1:
				drum(handle,Vector3(0,-0.294,0),0.119,0.583,RED)
				drum(handle,Vector3(0,0.416,0),0.055,0.544,SILVER,"metal")
			else:
				for s in [-1,1]: bar(handle,Vector3(s*0.22,-0.465,0.071),Vector3(-s*0.144,0.572,0.071),0.092,SILVER)
		"people":
			for j in v:
				var head := group(p,Vector3((j%3-1)*0.382 if v>1 else 0,0.398+floori(j/3.0)*0.545,0))
				head.scale = Vector3.ONE*(0.62 if v>1 else 1.08)
				drum(head,Vector3(0,0.218,0),0.232,0.404,c,"silk",0.557)
				bulb(head,Vector3(0,0.608,0),Vector3.ONE*0.182,IVORY)
		"chair":
			p.rotation.y = -0.46
			if v==1 or v==7:
				box(p,Vector3(0,1.117,-0.407),Vector3(0.96,0.714,0.133),WOOD)
				box(p,Vector3(0,1.16,-0.319),Vector3(0.842,0.499,0.097),SEA,"silk")
			if v==2 or v>=5:
				for x in [-1,1]:
					for z in [-1,1]: box(p,Vector3(x*0.392,0.376,z*0.392),Vector3(0.072,0.712,0.072),BRASS)
			if v==3 or v>=6: box(p,Vector3(0,0.748,0),Vector3(0.991,0.158,0.981),SEA,"silk")
			if v==4: torus(p,Vector3(0,0.25,0),0.55,0.026,PALE,false)
		"pipe","score":
			var seq:Array = [v] if kind=="pipe" else [[2,3,2,3,2],[1,1,5,2,3]][v]
			for i in seq.size():
				var pipe := group(p,Vector3(0 if kind=="pipe" else (i-2)*0.22,0,0))
				var h:float = seq[i]*0.22+0.32
				drum(pipe,Vector3(0,0.225+h/2,0),0.171 if kind=="pipe" else 0.099,h,GOLD,"metal")
				drum(pipe,Vector3(0,0.228+h,0),0.18 if kind=="pipe" else 0.106,0.066,c)
				if current.tune==v and kind=="score": plungers.append(pipe)
		"lock","book","door":
			var door := group(p)
			door.rotation.y = -0.28 if kind!="door" else -0.925*v
			box(door,mid,Vector3(1,1.341,0.23),c)
			for s in [-1,1]:
				box(door,mid+Vector3(0.442*s,0,0.123),Vector3(0.043,1.335,0.036),GOLD)
				box(door,mid+Vector3(0,0.574*s,0.123),Vector3(1,0.042,0.036),GOLD)
			if kind=="lock":
				for i in 4: coin(door,mid+Vector3((i-1.5)*0.2,0,0.152),0.071,0.077,JADE if i<v else RED,"lit")
			elif kind=="door": bulb(door,mid+Vector3(0.263,0,0.205),Vector3.ONE*0.093,GOLD,"metal")
			else:
				for j in 4: box(door,mid+Vector3(0,0.294-j*0.126,0.142),Vector3(0.601,0.023,0.02),IVORY)
		"motor":
			drum(p,mid,0.439,0.968,c,"metal").rotation.z = PI/2
			for j in 5: torus(p,Vector3(0.14*(j-2),0.84,0),0.446,0.028,GOLD,false).rotation.z = PI/2
			drum(p,mid,0.085,1.391,SILVER,"metal").rotation.z = PI/2
		"pearl":
			drum(p,Vector3(0,0.399,0),0.474,0.29,c,"metal",1.14)
			bulb(p,Vector3(0,0.938,0),Vector3.ONE*0.449,IVORY,"silk")
			torus(p,Vector3(0,0.539,0),0.542,0.036,GOLD,false)
