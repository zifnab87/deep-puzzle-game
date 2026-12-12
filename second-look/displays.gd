extends "res://craft.gd"
const Rules = preload("res://exhibits.gd")

var game:Rules
var targets := []
var parts := []
var plinths := []
var hover := -1
var phone_lamp:OmniLight3D
var drawers := []
var shutter:Node3D
var join:Node3D
var right_ray:Node3D
var moons := []
var grid := []
var probes := []
var samples := {}
var board:Node3D
var compare := false

func zone(id:int,node:Node3D,p:Vector3,w:float,h:float,action:String):
	targets.append([id,node,p,w,h,action])

func build(rules:Rules):
	game = rules
	match game.index:
		0: showcase()
		1: beam()
		3: cosmos()
		5: windows()
		6: inspection()
		7: checker()
	update(1.0,0,-1,Vector2.ZERO)

func shadow(parent:Node3D,w:float,d:float):
	haze(parent,Vector3(0,0.008,0),w,d,Color("060718d9"),true)

func stand(parent:Node3D,r:float,golden:=false):
	shadow(parent,3*r,2.4*r)
	drum(parent,Vector3(0,0.06,0),r,0.1,GOLD if golden else BRASS,"metal")
	drum(parent,Vector3(0,0.139,0),r*0.98,0.08,INK,"silk")
	torus(parent,Vector3(0,0.183,0),r*0.93,0.012,PALE if golden else GOLD,false)

func frame(w:float,h:float) -> Node3D:
	var p := group(self,Vector3(0,2.37,-0.14))
	p.rotation.x = -0.15
	p.scale = Vector3.ONE*(2.44/(h+0.24))
	box(p,Vector3(0,0,-0.16),Vector3(w+0.24,h+0.24,0.24),GOLD,"metal")
	box(p,Vector3(0,0,-0.04),Vector3(w+0.175,h+0.175,0.06),INK)
	for s in [-1,1]:
		for t in [-1,1]:
			coin(p,Vector3(s*(w/2+0.04),t*(h/2+0.04),0),0.035,0.02,GOLD,"metal")
	return p

func showcase():
	phone_lamp = lamp(self,Vector3(0,3.8,0.8),Color("ffcd84"),0.1,3.5)
	for s in [-1,1]:
		var bin := group(self,Vector3(2.84*s,1.14,0))
		shadow(bin,1.59,1.5)
		box(bin,Vector3(0,0.325,0),Vector3(0.98,0.62,0.91),Color("362337"))
		box(bin,Vector3(0,0.32,0.46),Vector3(0.86,0.49,0.04),GOLD,"metal")
		box(bin,Vector3(0,0.32,0.49),Vector3(0.81,0.44,0.025),INK)
		box(bin,Vector3(0,0.635,0),Vector3(1.02,0.07,0.97),GOLD,"metal")
		box(bin,Vector3(0,0.673,0),Vector3(0.85,0.018,0.27),INK,"lit")
		tag(bin,Vector3(0,0.405,0.51),"STOCK",0.125,PALE)
		drawers.append(tag(bin,Vector3(0,0.205,0.51),"0",0.142,JADE))
		zone(5 if s==-1 else 6,bin,Vector3(0,0.4,0.12),1.25,1.08,"Retrieve a phone")
	for i in 5:
		var x := (i-2)*0.875
		var base := group(self,Vector3(x,1.144,0))
		stand(base,0.427,i==2)
		plinths.append(base)
		var device := group(self,Vector3(x,1.335,0))
		parts.append(device)
		var edge := GOLD if i==2 else Color("afa9bf")
		var body := group(device,Vector3(0,0.81,0))
		body.rotation.x = -0.13
		var corners := [Vector2(-1,1),Vector2(-1,-1),Vector2(1,-1),Vector2(1,1)]
		for xy in corners:
			coin(body,Vector3(xy.x*0.296,xy.y*0.726,0),0.093,0.124,edge,"metal")
		box(body,Vector3.ZERO,Vector3(0.776,1.452,0.124),edge,"metal")
		box(body,Vector3.ZERO,Vector3(0.592,1.636,0.124),edge,"metal")
		box(body,Vector3(0.392,0.23,0),Vector3(0.018,0.22,0.055),PALE,"metal")
		var surface := QuadMesh.new()
		surface.size = Vector2(0.76,1.62)
		var material := ShaderMaterial.new()
		material.shader = preload("res://glass.gdshader")
		material.set_shader_parameter("tint",float(i))
		put(body,surface,Vector3(0,0,0.064),material)
		zone(i,device,Vector3(0,0.82,0),0.84,1.85,"Gold stand" if i==2 else "Put away")
	haze(self,Vector3(0,2.5,-0.52),3.7,3.7,Color(1.0,0.66,0.24,0.22))
	plaque(self,Vector3(0,1.26,0.78),1.34,"A U R A   5",0.116)

func beam():
	var p := frame(6.12,2.46)
	box(p,Vector3.ZERO,Vector3(6.12,2.46,0.016),Color("10202e"),"lit")
	# y = 0.32 x across all three segments.
	for s in [-1,1]:
		var ray := group(p)
		if s==1: right_ray = ray
		var end := Vector3(2.55*s,0.816*s,0.07)
		var start := Vector3(0.85*s,0.272*s,0.07)
		bar(ray,start,end,0.038,JADE,"lit")
		coin(ray,end,0.14,0.095,GOLD,"metal")
		coin(ray,end+Vector3(0,0,0.053),0.089,0.02,JADE,"lit")
		if s==1:
			zone(0,ray,Vector3(1.76,0.59,0.1),2.02,0.78,"Slide the receiver")
			for i in range(-4,5):
				box(p,Vector3(2.87,0.816+0.09*i,0.055),Vector3(0.117,0.012,0.02),GOLD,"lit")
	join = group(p)
	bar(join,Vector3(-0.88,-0.2816,0.07),Vector3(0.88,0.2816,0.07),0.035,PALE,"lit")
	shutter = group(p)
	box(shutter,Vector3(0,0,0.15),Vector3(1.72,2.52,0.135),Color("715278"),"silk")
	for s in [-1,1]:
		box(shutter,Vector3(s*0.85,0,0.25),Vector3(0.037,2.54,0.07),GOLD,"metal")
	for j in 17:
		box(shutter,Vector3((j-8)*0.09,0,0.223),Vector3(0.023,2.47,0.028),Color("926d85"))
	box(shutter,Vector3(0,1.13,0.33),Vector3(0.83,0.105,0.22),GOLD,"metal")
	zone(1,shutter,Vector3(0,0.06,0.23),1.78,2.62,"Pull the shutter")

func cosmos():
	var p := frame(6.43,2.72)
	box(p,Vector3.ZERO,Vector3(6.43,2.72,0.01),Color("131632"),"lit")
	for i in 2:
		var system := group(p,Vector3((i-0.5)*3.11,0,0.04))
		coin(system,Vector3.ZERO,0.322,0.06,Color("ffb747"),"lit")
		zone(i,system,Vector3.ZERO,2.94,2.65,"Resize planets")
		for k in 12:
			var dir := Vector3(cos(k*TAU/12),sin(k*TAU/12),0)
			bar(system,dir*0.338,dir*0.369,0.013,GOLD,"lit")
		var ring := group(system)
		parts.append(ring)
		for j in 6:
			moons.append(coin(ring,Vector3.ZERO,0.42,0.026,Color("89ccff"),"lit"))

func windows():
	var p := frame(5.3,2.94)
	box(p,Vector3.ZERO,Vector3(5.32,2.96,0.016),Color("fafaf9"),"lit")
	for j in 5:
		for i in 9:
			grid.append(box(p,Vector3((i-4)*0.59,(2-j)*0.59,0.055),Vector3(0.479,0.479,0.054),Color("030309"),"lit"))
	for j in 4:
		for i in 8:
			var n := i+8*j
			var spot := group(p,Vector3((i-3.5)*0.59,(1.5-j)*0.59,0.065))
			if n in Rules.CONTACTS:
				parts.append(coin(spot,Vector3.ZERO,0.051,0.012,Color("aaaaaa"),"lit"))
			zone(n,spot,Vector3.ZERO,0.46,0.46,"Inspect lamp")

func inspection():
	for i in 4:
		var x := (i-1.5)*1.655
		var base := group(self,Vector3(x,1.143,0))
		stand(base,0.64)
		drum(base,Vector3(0,0.38,0),0.053,0.59,GOLD,"metal")
		var tile := group(self,Vector3(x,2.38,0))
		parts.append(tile)
		box(tile,Vector3.ZERO,Vector3(1.34,1.84,0.146),GOLD,"metal")
		for side in [0,1]:
			var face := group(tile)
			face.rotation.y = side*PI
			box(face,Vector3(0,0,0.085),Vector3(1.27,1.77,0.04),Color("122639"),"silk")
			var item:String = [["SUN","MOON","2","3"],["2","3","MOON","SUN"]][side][i]
			if item=="SUN":
				coin(face,Vector3(0,0.046,0.122),0.244,0.02,GOLD,"lit")
				for k in 12:
					var v := Vector3(cos(k*TAU/12),sin(k*TAU/12),0)
					var c := Vector3(0,0.046,0.13)
					bar(face,c+v*0.306,c+v*0.436,0.033,GOLD,"lit")
			elif item=="MOON":
				coin(face,Vector3(0,0.046,0.12),0.377,0.021,CREAM,"lit")
				coin(face,Vector3(0.14,0.138,0.14),0.305,0.02,Color("142b40"),"lit")
			else: tag(face,Vector3(0,0.1,0.13),item,0.77,CREAM)
			tag(face,Vector3(0,-0.63,0.13),item if item.length()>1 else "NO. "+item,0.12,PALE)
		zone(i,tile,Vector3.ZERO,1.47,1.96,"Test tile")

func checker():
	board = frame(4.69,2.93)
	for n in Rules.WIDTH*Rules.HEIGHT:
		var v := Rules.shade(n)
		var pos := cell(n)
		if n == Rules.SOURCE or Rules.shadow_cell(n):
			samples[n] = box(board,pos,Vector3(0.586,0.586,0.107),Color8(v,v,v),"lit")
			samples[n].visible = false
		if Rules.shadow_cell(n): zone(n,board,pos,0.585,0.585,"Lift sample")
		if n==Rules.SOURCE:
			for s in [-1,1]:
				for t in [-1,1]:
					var corner := pos+Vector3(0.28*s,0.28*t,0.061)
					bar(board,corner,corner-Vector3(0.127*s,0,0),0.024,Color("ffd057"),"lit")
					bar(board,corner,corner-Vector3(0,0.127*t,0),0.024,Color("ffd057"),"lit")
	var print_mesh := QuadMesh.new()
	print_mesh.size = Vector2(8*0.586,5*0.586)
	var ink := StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var print_tex := Image.create_empty(8*80,5*80,false,Image.FORMAT_RGB8)
	for y in 5*80:
		var j := floori(y/80.0)
		var left := 5.24-0.42*y/80.0
		for x in 8*80:
			var i := floori(x/80.0)
			var n := i+8*j
			var light := (i+j)%2==1
			var shade := 224 if light else 121
			var dark:int = Rules.shade(n) if Rules.shadow_cell(n) else (140 if light else 47)
			var alpha := 1.0-smoothstep(0.92,1.31,absf(x/80.0-left-0.96))
			var v := roundi(lerpf(shade,dark,alpha))
			print_tex.set_pixel(x,y,Color8(v,v,v))
	ink.albedo_texture = ImageTexture.create_from_image(print_tex)
	put(board,print_mesh,Vector3(0,0,0.075),ink)
	var roll := group(board,Vector3(1.25,1.42,0.29))
	drum(roll,Vector3(0,0.13,0),0.4,0.62,Color("279878"),"silk")
	drum(roll,Vector3(0,0.453,0),0.39,0.032,GOLD,"metal")
	torus(roll,Vector3(0,0.48,0),0.21,0.022,INK,false)
	for s in [-1,1]:
		var arm := group(board,Vector3(0.3*s,-0.18,0.63))
		probes.append(arm)
		box(arm,Vector3(0,0,-0.135),Vector3(0.614,0.719,0.13),GOLD,"metal")
		zone(40,arm,Vector3.ZERO,0.66,0.72,"Return samples")

func cell(n:int) -> Vector3:
	return Vector3((n%8-3.5)*0.586,(2-floori(float(n)/8))*0.586,0.025)

func slide_value(id:int,delta:Vector2) -> int:
	match game.index:
		0: return signi(roundi(delta.x)) if absf(delta.x)>25 else (-1 if id<2 else 1)
		1: return clampi(game.state[0]-roundi(delta.y/12.0),-4,4)
		3:
			var step := -delta.y
			return clampi(game.state[id]+roundi(step/48.0),0,2)
	return -1

func enabled(id:int) -> bool:
	match game.index:
		0: return id>=5 or game.state[id]==0
		7: return (id!=40 or game.state[0]!=-1)
	return true

func update(dt:float,time:float,drag:int,delta:Vector2):
	var st:Array = game.state
	var u := 1.0-exp(-14.0*dt)
	var reveal := compare and game.solved
	match game.index:
		0:
			var stored:int = 5-st.count(0)
			phone_lamp.light_energy = lerpf(phone_lamp.light_energy,0.2 if reveal else 0.18*stored*stored,u)
			for i in 5:
				var p:Node3D = parts[i]
				var side:int = 0 if reveal else st[i]
				var goal := Vector3((i-2)*0.875,1.335,0)
				plinths[i].position.y = lerpf(plinths[i].position.y,0.87 if side!=0 else 1.144,u)
				if side!=0: goal = Vector3(side*2.84,1.56,0)
				elif i==2 and game.solved and not reveal:
					goal.y += 0.2+0.038*sin(time*1.6)
					p.rotation.y = lerpf(p.rotation.y,0.24*sin(time*1.4),u)
				else: p.rotation.y = lerpf(p.rotation.y,0,u)
				if i==drag and i!=2:
					goal.x = clampf(goal.x+delta.x/133.0,-3.18,3.18)
					goal.y = clampf(goal.y-delta.y/133.0+0.14,1.4,2.4)
					goal.z = 0.64
				elif hover==i and i!=2 and side==0: goal.y+=0.075
				p.position = p.position.lerp(goal,u)
				p.scale = p.scale.lerp(Vector3.ONE*(0.003 if side else 1.0),u)
				p.visible = p.scale.x>0.015
			for i in 2: drawers[i].text = "0" if reveal else str(st.count(-1 if i==0 else 1))
		1:
			var notch:int = slide_value(0,delta) if drag==0 else st[0]
			right_ray.position.y = lerpf(right_ray.position.y,0.09*notch,u)
			var dest := -2.13 if st[1] and not reveal else 0.0
			if drag==1: dest = clampf(dest-delta.y/130.0,-2.13,0)
			shutter.position.y = lerpf(shutter.position.y,dest,u)
		3:
			for i in 2:
				var level:int = slide_value(i,delta) if drag==i else st[i]
				var r:float = [0.105,0.244,0.413][level]
				var d:float = [0.49,0.704,0.909][level]
				for j in 6:
					var sat:Node3D = moons[i*6+j]
					var a := j*TAU/6
					sat.position = sat.position.lerp(Vector3(d*cos(a),d*sin(a),0),u)
					var radius := 0.001 if reveal else r
					sat.scale.x = lerpf(sat.scale.x,radius,u)
					sat.scale.z = sat.scale.x
		5:
			for item in grid:
				var sz := 0.001 if compare and not game.solved else 0.479
				item.scale.x = lerpf(item.scale.x,sz,u)
				item.scale.y = item.scale.x
			for i in 2: parts[i].visible = st[i]==0 or reveal
		6:
			for i in 4:
				var tile:Node3D = parts[i]
				var active := st.has(i) and not reveal
				var angle := PI if active and st.size()==2 else 0.0
				tile.rotation.y = lerpf(tile.rotation.y,angle,u*0.8)
				tile.position.y = lerpf(tile.position.y,2.38+(0.19 if active else (0.058 if i==hover else 0.0)),u)
		7:
			var raised:bool = st[0]>=0 and not reveal
			for n in samples:
				var picked:bool = raised and (n==Rules.SOURCE or n==st[0])
				var chip:Node3D = samples[n]
				var pos := cell(n)
				var target := Vector3((-1 if n==Rules.SOURCE else 1)*0.2929,-0.18,0.63)
				chip.position = chip.position.lerp(target if picked else pos,u*0.8)
				chip.visible = picked or chip.position.distance_to(pos)>0.015
				chip.scale.x = 0.586
			for arm in probes:
				arm.visible = raised
				arm.scale.x = lerpf(arm.scale.x,1.0 if raised else 0.01,u)
