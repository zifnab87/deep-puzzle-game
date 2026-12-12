extends "res://craft.gd"

const THEMES = [
	[Color("15505b"),Color("35d7b4")], [Color("392957"),Color("bd93ff")],
	[Color("672c45"),Color("ffa994")], [Color("163c66"),Color("5bb6ff")],
	[Color("752e32"),Color("ff9765")], [Color("223357"),Color("809aff")],
	[Color("155048"),Color("6fe9be")], [Color("35294d"),Color("d8b0fb")]
]
var leaves := []
var doors := []
var table:Node3D
var dust := []
var tone:Color
var glow:Color
var opening := 0.0
var arch_light:OmniLight3D

func build(index:int):
	tone = THEMES[index%THEMES.size()][0]
	glow = THEMES[index%THEMES.size()][1]
	var wall := tone.darkened(0.5)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = INK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d0dcff")
	env.ambient_light_energy = 0.52
	var sky := WorldEnvironment.new()
	sky.environment = env
	add_child(sky)
	var light := DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees = Vector3(-48,-34,0)
	light.light_color = Color("ffead5")
	light.light_energy = 0.85
	light.shadow_enabled = true
	light.directional_shadow_max_distance = 22
	light.shadow_bias = 0.03
	light.shadow_blur = 1.8
	lamp(self,Vector3(1.7,4.7,1.9),Color("ffddb5"),3.0,6.6)
	lamp(self,Vector3(-3.8,3.8,0.6),glow,2.4,5)
	box(self,Vector3(0,-0.13,0),Vector3(12,0.24,18),wall)
	for j in range(-5,6):
		box(self,Vector3(j*1.1,0,1.8),Vector3(0.012,0.009,12),BRASS)
		box(self,Vector3(0,0.001,j*1.1),Vector3(11,0.01,0.012),BRASS)
	for r in [3.95,4.04,4.34]:
		torus(self,Vector3(0,0,0),r,0.014,GOLD,false)
	box(self,Vector3(0,5.9,-3.9),Vector3(12,3,0.4),wall)
	box(self,Vector3(0,2.6,-7.75),Vector3(11,8,0.2),tone.darkened(0.7),"lit")
	var portal := group(self,Vector3(0,2.62,-7.49))
	haze(portal,Vector3.ZERO,7.3,6.6,Color(glow,0.78))
	for ring in [1.32,1.4,1.79,1.835]:
		torus(portal,Vector3(0,0,0.055),ring,0.013,PALE,true,"lit")
	for i in 48:
		var ray := Vector3(cos(i*TAU/48),sin(i*TAU/48),0)
		var origin := Vector3(0,0,0.075)
		bar(portal,origin+ray*1.42,origin+ray*(1.73 if i%2==0 else 1.56),0.014,GOLD,"lit")
	for i in 8:
		box(self,Vector3(0,0.014,-3.73-i*0.52),Vector3(3.84,0.03,0.026),GOLD,"lit")
	for j in 4:
		var frame := group(self,Vector3(0,0,-4.2-j*0.94))
		for s in [-1,1]:
			box(frame,Vector3(s*2.08,2,0),Vector3(0.2,5.4,0.22),GOLD,"metal")
			box(frame,Vector3(s*2.16,2,-0.5),Vector3(0.22,5.4,0.94),tone)
		box(frame,Vector3(0,4.25,0),Vector3(4.2,0.25,0.5),GOLD)
	for side in [-1,1]:
		var s:float = side
		box(self,Vector3(s*4.05,3,-3.9),Vector3(4.5,8,0.4),tone)
		box(self,Vector3(s*5.25,3,2),Vector3(0.24,8,11.6),tone.darkened(0.3))
		for j in 10:
			box(self,Vector3(5.09*s,2.6,-3.55+j*0.85),Vector3(0.035,5.8,0.03),BRASS,"metal")
		for j in 22:
			var x := 2.15+j*0.142
			box(self,Vector3(s*x,2.36,-3.66),Vector3(0.087,5.5,0.09),tone.lightened(0.06))
		for j in 3:
			var x := (1.87+j*0.12)*s
			box(self,Vector3(x,2.2,-3.44),Vector3(0.07,4.4,0.16),GOLD if j!=1 else INK,"metal")
		for y in [0.18,0.28,1.25,4.28,4.38,4.97]:
			box(self,Vector3(s*3.59,y,-3.54),Vector3(3.2,0.044,0.1),GOLD,"metal")
			box(self,Vector3(s*5.07,y,0.8),Vector3(0.12,0.04,8.8),BRASS)
		var d := group(self,Vector3(0.92*s,0,-3.58))
		doors.append(d)
		box(d,Vector3(0,2.3,0),Vector3(1.84,4.6,0.17),tone.darkened(0.56))
		for k in [-0.86,-0.79,0.79,0.86]:
			box(d,Vector3(k,2.25,0.1),Vector3(0.02,4.48,0.023),BRASS,"metal")
		for j in 9:
			bar(d,Vector3(-0.88*s,1.76,0.13),Vector3(s*(j*0.19-0.8),4.34,0.13),0.015,BRASS)
		for y in [0.26,0.42,4.19]:
			box(d,Vector3(0,y,0.1),Vector3(1.64,0.035,0.045),GOLD,"metal")
		coin(d,Vector3(-0.64*s,2.05,0.13),0.115,0.2,GOLD,"metal")
		fixture(Vector3(s*3.65,3.04,-3.34))
		if index%2==1: orrery(Vector3(4.0*s,0,-1.24),s,index)
		else: planter(Vector3(4.08*s,0,-1.23),s)
	for j in 3:
		box(self,Vector3(0,4.41+0.12*j,-3.4),Vector3(3.8+0.24*j,0.07,0.18),GOLD,"metal")
	coin(self,Vector3(0,4.47,-3.21),0.41,0.14,GOLD,"metal")
	coin(self,Vector3(0,4.47,-3.13),0.38,0.085,INK)
	tag(self,Vector3(0,4.47,-3.076),"%02d"%(index+1),0.26,PALE)
	arch_light = lamp(self,Vector3(0,3,-3.08),glow,0,4)
	table = group(self)
	for tier in [[0.08,3.58,0.15,INK],[0.18,3.48,0.052,GOLD],[0.53,3.33,0.71,tone.darkened(0.34)],[0.88,3.55,0.10,BRASS],[0.955,3.66,0.05,GOLD],[1.028,3.68,0.10,INK],[1.09,3.62,0.03,GOLD],[1.116,3.55,0.044,tone.darkened(0.45)]]:
		var layer := drum(table,Vector3(0,tier[0],0),tier[1],tier[2],tier[3],"metal" if tier[3]==GOLD else "",1.0,96)
		layer.scale.z *= 0.457
	for i in 61:
		var a := PI*i/60
		drum(table,Vector3(cos(a)*3.327,0.52,sin(a)*1.52),0.035,0.65,BRASS if i%5==0 else tone,"metal",1.0,8)
	var rim := torus(table,Vector3(0,1.14,0),3.41,0.012,GOLD,false)
	rim.scale.z *= 0.457
	var rng := RandomNumberGenerator.new()
	rng.seed = 178+index
	for i in 46:
		var p := Vector3(rng.randf_range(-4.7,4.7),rng.randf_range(0,5),rng.randf_range(-2.8,-1.0))
		var mote := box(self,p,Vector3.ONE*rng.randf_range(0.01,0.026),PALE,"lit")
		mote.rotation.z = PI/4
		dust.append([mote,p])

func fixture(pos:Vector3):
	var f := group(self,pos)
	box(f,Vector3.ZERO,Vector3(0.5,2.45,0.15),INK)
	for i in [-1,1]:
		box(f,Vector3(0.22*i,0,0.09),Vector3(0.03,2.38,0.04),GOLD,"metal")
		var cap := box(f,Vector3(0,i*1.17,0.1),Vector3(0.34,0.34,0.075),GOLD,"metal")
		cap.rotation.z = PI/4
		drum(f,Vector3(0,i*0.71,0.24),0.18,0.18,GOLD,"metal")
	drum(f,Vector3(0,0,0.24),0.137,1.32,PALE,"lit")
	lamp(f,Vector3(0,0,0.49),Color("ffbb65"),2,3.1)
	haze(f,Vector3(0,0,0.41),1.75,3.0,Color(1,0.6,0.2,0.36))

func planter(p:Vector3,s:float):
	var plant := group(self,p)
	drum(plant,Vector3(0,0.54,0),0.32,1.1,INK,"metal",1.62,16)
	drum(plant,Vector3(0,1.08,0),0.54,0.09,GOLD,"metal")
	drum(plant,Vector3(0,0.2,0),0.365,0.05,GOLD,"metal")
	for j in 19:
		var b := group(plant,Vector3(0,1,0))
		b.rotation.y = j*2.395
		b.rotation.z = s*(0.14+0.063*j)
		var size := 1.32-0.032*j+0.065*(j%3)
		var leaf := bulb(b,Vector3(0,size,0),Vector3(0.16,size,0.052),[Color("266357"),Color("409579"),Color("265d58")][j%3],"silk")
		leaf.rotate_y(0.24*j)
		leaves.append([b,b.rotation.z])

func orrery(p:Vector3,s:float,index:int):
	var g := group(self,p)
	drum(g,Vector3(0,0.85,0),0.43,1.66,INK,"silk",0.9,10)
	for h in [0.24,1.57,1.66]:
		drum(g,Vector3(0,h,0),0.435,0.042,GOLD,"metal")
	drum(g,Vector3(0,1.98,0),0.038,0.68,GOLD,"metal")
	var globe := group(g,Vector3(0,2.32,0))
	bulb(globe,Vector3.ZERO,Vector3.ONE*0.22,glow,"silk")
	haze(globe,Vector3(0,0,0.246),1.3,1.35,Color(glow,0.28))
	for j in 3:
		var orbit := group(globe)
		orbit.rotation.z = s*(0.6*j+0.125*index)
		orbit.rotation.y = 0.26+0.48*j
		torus(orbit,Vector3.ZERO,0.41+j*0.086,0.018,GOLD)
		bulb(orbit,Vector3(0.41+j*0.086,0,0),Vector3.ONE*0.052,PALE,"metal")
		leaves.append([orbit,orbit.rotation.z])

func advance(dt:float,time:float,solved:bool):
	opening = move_toward(opening,1.0 if solved else 0.0,dt*1.18)
	for i in 2:
		doors[i].position.x = (-1 if i==0 else 1)*(0.92+smoothstep(0,1,opening)*1.89)
	arch_light.light_energy = opening*2.4
	for j in dust.size():
		var pair:Array = dust[j]
		pair[0].position = Vector3(pair[1].x+0.12*sin(j+time*0.4),fmod(pair[1].y+time*(0.03+0.01*(j%4)),5.3),pair[1].z)
	for j in leaves.size():
		leaves[j][0].rotation.z = leaves[j][1]+sin(j+time*0.7)*0.019
